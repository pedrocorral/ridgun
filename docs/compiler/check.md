# front/check: function reference

Stages 5 and 6 (design 05, 11, 12): N to T. Stage 5 types every function by equations solved in the order of the components of the calls (callees first), each unknown fixed where it is fixed or said at its place; stage 6 checks T: the cover of every choice, the safety of the lines of `||`, the rules of tensors and processors, and the rules of `--strict` (on S and on T). `compose` is the wiring; every other file computes.

## `lib/front/check/compose.ridgun` (437 lines)

| Function or type | Line | What it does |
|---|---|---|
| `type program` | 44 | The typed core of every function, with what each said. |
| `operators typed` | 52 | The rows of each operator, by the symbol the operator is read by: each with its type, as its row signs it (`typed rows`). |  |
| `rows noted` | 55 | — |  |
| `row signed` | 59 | — |  |
| `contraction called` | 63 | Whether a call is one of `@`, the product of the algebra of indices. |
| `checked in` | 67 | What typing a function says: a type error names the function (`held by`, ADR-0035 point 5). |
| `type function` | 70 | Types one function: builds the equations from its signature and its body nodes, solves them, and writes the typed function. |
| `check program` | 84 | What the checks say of the program, and what each function does: the marks first, then each check asks T and the marks, and changes nothing. The texts of the files name a local by the word written where it is bound. A function whose signature was read in error is not checked: its error is said where the signature is, and what a check would say of it rests on that reading. |
| `strict program` | 97 | The strict rules (12), over the files that no library brought, in two entries, as each reads another data: how the files are written (S), asked while the trees stand, and what the lines of the functions drop (T, with the facts of the checks). | 1.1.68.165 |
| `strict values` | 101 | What strict mode says of the values dropped in the functions of the project. | 1.1.68.165 |
| `signature in error` | 106 | A signature that holds the type of an error: it was said where it was written, and the function rests on it. |
| `function faults` | 111 | The faults of one typed function: its match and variant faults followed by its idle lines. |
| `naming of` | 114 | The way to write the symbols and locals of one function in messages, with the function named in the context text. |
| `source shown` | 118 | A node as it is written in its file. |
| `local written` | 124 | A local by the word written where it is bound. |
| `word at place` | 129 | — | 1.1.68.172 |
| `catalog of` | 137 | What the matrix knows of the types: the variants each type declares, the parts of each, what each member of a union holds, the type of lists, and what tells whole the values of a type the registry holds as a word or a block of its own. |
| `kinds of types` | 141 | — | 1.1.68.176 |
| `type told` | 144 | — | 1.1.68.176 |
| `variants by type` | 151 | The constructors of each type, in the order of their rows, each with what its signature says it is: an `expand type` names its type, and the owner stage 3d found is the one that holds. A constructor with no signature was said in stage 3d, and the program is refused. |
| `variant of type` | 154 | Adds a constructor to the list of the constructors of its type when it is a constructor whose expansion is not refused. |
| `ctor told` | 160 | A constructor by its parts: a member of a union has one, the value it holds. | 1.1.68.173 |
| `letters` | 166 | The letters written for the variables of the function's signature, by number, for what is said. |
| `letter put` | 171 | Adds a letter word to the map under a variable number. |
| `node equations` | 176 | A name of two meanings waits on the type of its local, and holds the constraints of each meaning until it is known (FR-COMP-031 point 16; ASSUMPTIONS A158). |
| `meaning held` | 186 | One meaning of a name, held: its constraints, the places of its nodes, what reading it said. |
| `spanned nodes` | 191 | The nodes whose places are known at once: every node but those of a meaning of a name, whose places are known when that meaning is kept. |
| `spanned kids` | 195 | The nodes under a node whose places are known at once: none under a meaning of a name. |
| `meaning equations` | 201 | The constraints of one meaning of a name: the node is it, and what each of its nodes must hold. |
| `fn sites` | 206 | The places of every node and pattern, of every local, and of every variable of a type written alone in the signature, with their spans and their types. |
| `own site` | 213 | A place with an unknown of its own and none written for it: it stands where the body does. |
| `solved` | 224 | The constraints `cs` are all woken at the start, each at its node, so the first time one is met and every other time go by one order (`woken put`): what a value is, and all that follows from it, is known before a use further on is met. Met in a line of their own first, a use told a name its type while the value still waited, and the fault was said at the value. Then those that compare types the first give (`alike`): they are met when the types the first give are known, so what does not fit is said where the two types meet. The types found are the same in any order; only the constraint that says a fault depends on it. |
| `met last` | 227 | — | 1.1.68.169 |
| `settle` | 232 | Repeats defaulting and releasing of held types until the solver state stops progressing. |
| `defaulted` | 235 | Repeats the flow step and the defaulting step until the solver state stops progressing. |
| `flow` | 238 | Repeats the run step and the release of open choices until the solver state stops progressing. |
| `run` | 241 | Repeats solver rounds until the state stops progressing. |
| `round` | 249 | A round (11-compose-types): the constraints woken at the least node are taken and each is run, until none is left. A held constraint waits on its unknowns, so only a binding that can change its verdict runs it again: the work of a function is its constraints and its bindings, never rounds times constraints held. A constraint woken is a fact not yet read, so a round never ends with one. |
| `known of` | 255 | Collects the built-in types and tables the type stage reads, or reports an internal fault when a built-in is missing. |
| `lists of` | 261 | The rows of `listed groups`, each with the place of the list that gives the size of its group. |
| `lanes of` | 265 | The type of each lane of a group, with its bits (`group elements`). |
| `lane row` | 268 | The type of one lane word, with its bits, when the registry has the type. |
| `regroups of` | 275 | The rows of `group conversions`, each with the type of the lanes of the group it gives; i is the type of whole numbers, the lane of `u64`. |
| `regroup rows` | 278 | The rows of the conversion to one width, each with the type of its lanes. |
| `width lane` | 283 | The type of the lanes of a width: whole numbers for `u64`, else the type of its word. |
| `pick rows` | 291 | Pairs every symbol written with a word with an index. |
| `met notes` | 295 | The notes of the registry whose two types are rows of the program (`type notes`). | 1.1.68.172 |
| `met note` | 298 | — | 1.1.68.172 |
| `makers of` | 304 | The agent forms of the registry, each with its row and the type of what it makes. |
| `maker row` | 307 | The agent maker described by a row of the form table, when its declaration and made type exist; text rows give none. |
| `made type` | 317 | The type symbol of what an agent form makes, by the type the registry writes for it. |
| `made row type` | 335 | — |
| `read pair` | 339 | The types named by a pair of runtime types. |
| `prim of` | 342 | The type constructor with no arguments named by a word, if its row exists. |
| `prim named` | 348 | A type of the registry with no parameters by the type it writes: a primitive, or a type named. |
| `prim or error` | 354 | The type held by an optional type, or the error type when there is none. |
| `members told` | 359 | The members of each union, in the order they are declared (`grouped` puts each before those it has). | 1.1.68.175 |
| `member of union` | 364 | Adds a member to the group of its owning union when it has an owner. |
| `union told` | 369 | What is known of the members of one union: the member that holds each type, those that hold a union, and all. | 1.1.68.175 |
| `type of member` | 375 | The type a member holds, by its number: none for one with no signature. | 1.1.68.175 |
| `held types` | 382 | Marks the types that are held by some member as a map from symbol number to true. |
| `follows by type` | 390 | For each type whose values are made of parts, whether each of its parameters follows a member (ADR-0039 rule 4: `Result T ReplyErr` holds where `Result T AppErr` is expected): the types some constructor makes, and the list, whose parts are its items. A parameter that stands in a function type, in a tensor or in a type made of no parts (`Agent`) does not follow, for the member would be given a value of another; nor does one that stands where a parameter that does not follow is given. So each parameter is a node, and what the first ones reach is lost. |
| `StandsBy` | 399 | What a place in a part rests on: it follows a member when each parameter it is given to does, by the type and the place of each; or it never does. | 1.1.68.176 |
| `ParamsStood` | 402 | The parameters that never follow; and by the type of a parameter, those that rest on it, each with its place. | 1.1.68.176 |
| `params counted` | 404 | The number of parameters of the type a constructor makes. | 1.1.68.176 |
| `parts stood` | 409 | What each parameter of a type rests on in the parts of one constructor. | 1.1.68.176 |
| `places under` | 414 | The types inside a type, each with what its place rests on. | 1.1.68.176 |
| `param stands` | 420 | The variable a type is, with what its place rests on. | 1.1.68.176 |
| `param stood` | 425 | One place of a parameter added to what is known of it. | 1.1.68.176 |
| `params resting` | 430 | The parameters that rest on one that does not follow. | 1.1.68.176 |
| `param before` | 433 | The order of two parameters. | 1.1.68.176 |
| `params of made` | 436 | The number of arguments of a constructed type, and 0 for any other type. |
| `int list` | 446 | The integers from the first bound up to, not including, the second, appended after an accumulator and in order. |
| `scope ctors` | 453 | For each kind of quota whose value is made of two constructors, the constructors of those names (ASSUMPTIONS A127). |
| `scope ctor pair` | 456 | For a scope kind that wraps a pair of types, the kind with the constructors named by the held and the wrapping types; none for other kinds. |
| `ctors named` | 461 | The constructors whose row name equals a word. |
| `ctor if named` | 464 | Adds a constructor to the list when its row name equals a word. |
| `rows written` | 470 | The rows of the registry written for a built-in of that name. |
| `row if written` | 473 | Adds a symbol to the list when its declaration is written as the row of the given name (`written name`). |

## `lib/front/check/cover.ridgun` (304 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `MatchKind` | 26 | Which written form a match is. |
| type `Naming` | 29 | How what cover says names things: a symbol, a local of the function, the function. |
| `match faults` | 35 | What cover says of one function. The clauses written for one processor (`on x64`, the variants of `arch`, at the places `variants` gives) are the body of that processor, not alternatives of the portable clauses: each is matched alone. |
| `written for all` | 38 | Removes from clause matches the arms that lie inside the given variant spans, and leaves other matches as they are. |
| `as match` | 44 | A node as a match with its kind, or nothing. The body of a function is the match of its clauses on its parameters (`function of clauses`), of no value when it has none; so that is asked first, and any other match of no value is a block of guards. |
| `local of` | 80 | The local an expression names, if the expression is a local. |
| `check match` | 84 | The faults of one match: the values its arms do not take and the arms that cannot be reached. |
| `written in error` | 124 | A match whose patterns or values hold what could not be read was said where it was read. |
| `pat in error` | 127 | Whether a pattern or any part of it is a pattern error. |
| `arm rows` | 134 | The rows of the arms of a match of n values: one for each way to take each arm, in the order they are tried, numbered so. |
| `arm row` | 137 | The row of the coverage matrix for one arm: its patterns as plain patterns, whether it has a condition, and its number. |
| `of columns` | 142 | The patterns of an arm, one for each value matched: one pattern over several values (a sequence of parameters bound at once) is the pattern of the tuple of those values. |
| `missing said` | 152 | A guard block writes `otherwise`, a rule of its form that stage 4 says; the clauses are said at the function, alternatives at the first constructor they write (FR-COMP-046 point 3). |
| `match place` | 158 | The place a match is reported at: the first head of its first alternative row when it is a match of alternatives, otherwise the place of the expression. |
| `row heads` | 165 | The places of the patterns of a row that test a head, outer before inner, left before right. |
| `tested place` | 169 | The place of a pattern that tests a head. |
| `tested parts` | 175 | The parts of a pattern that tests a head; a pattern that tests none has no head inside it. |
| `missing text` | 180 | The message that says which values or arguments no clause or alternative takes, with the way to fix it. |
| `witnesses text` | 186 | The witnesses written one after another, separated by spaces. |
| `missing` | 193 | Values of the columns that no row takes, one for each column, or nothing (algorithm I). When the first column holds every head of its type, each head is tried with the rows that go on, one for those no row tells apart (`heads alike`); else the rows of a name go on, and the value is a head the column does not hold. |
| `absent or any` | 206 | With no head in the column, any value is missing. |
| `missing of heads` | 211 | The witnesses of values left uncovered when trying each head in turn; the first head that leaves something uncovered gives the answer, none when all are covered. |
| `needless` | 222 | Of the patterns `or` joins, one that takes every value makes the others needless (FR-COMP-038, several patterns for one result, point 6): for each arm with one, its row and the rows of the others. |
| `wide among` | 227 | — |
| `needless said` | 233 | — |
| type `Reached` | 239 | The faults said so far, and the rows before the next arm with no condition, held by head. |
| `useless said` | 241 | The faults of every arm that is never reached: the arms in their order, the rows before each grouped as the walk goes. Why: each arm took the rows before it by a walk of all of them (`rows filter`), and specialised them by a walk again, the square of the arms (FINDINGS E476). |
| `arm seen` | 244 | One arm checked against the rows before it; a row of no condition then joins them (`row put`). |
| `arm reached` | 250 | The fault of one arm when the arms before it already take every value it takes; no fault when it is reached. The arms said with it are the rows of a name before it. |
| `arm place` | 256 | An alternative is said at the first constructor it writes; any other arm where it was written, the place its row carries (`row_at`). Why: the arm was looked up by its number among the arms, with a made-up arm at the start of file 0 for a number that is none (law 5: no default); the row now carries the place of its arm, so no lookup is left. |
| `useless text` | 265 | Where an arm was written: its first pattern, else its condition, else its result. An arm after one that takes every value with no condition is said by that arm: `otherwise`, a name; any other is said with the arms before it. |
| `takes every value` | 270 | Whether every pattern of a row is a name or a wildcard. |
| `after every value` | 275 | After a clause of names, a clause is said as after any clauses that take its values; after an alternative of a name, the name ends the alternatives; after `otherwise`, the block ends. |
| `named in` | 282 | The first local bound by name in a row's patterns, if any. |
| `named pat` | 285 | The local bound by a pattern that is a plain name, if it is one. |
| `first named` | 289 | The place of the first entry of a name, or -1. |
| `after some values` | 293 | The message that says a clause, alternative or guard is never reached because those before it take its values. |
| `pats text` | 303 | The patterns of a row as written: the parameters of a clause one after another, the values of alternatives as the tuple they were. An arm as written: alternatives of several values as a tuple; an alternative of `_` only is `otherwise`, the one way to write it (`/ _ =>` does not compile, FR-COMP-038). |
| `pats written` | 311 | The patterns of a row written as source text and joined by spaces. |
| `is wild` | 314 | Whether a pattern is the wildcard. |
| `useful` | 322 | Whether some value of the columns is taken by the patterns and by none of the rows (algorithm U). A head in the pattern goes on with the rows of that head; several heads try each the column holds, and the rows of a name for one it does not hold; a name tries every head of a closed type the column holds whole, else goes on with the rows of a name. |
| `useful under` | 336 | The same, for the values with head h of a column whose pattern q reads no part of it. |

## `lib/front/check/declarations.ridgun` (294 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Unions` | 33 | What the rules read: the rows, the signatures, the members of each union by its symbol with the type each holds, the constructors of each type, the catalog, the name of a symbol, and the ways round of the unions that hold themselves. |
| `declaration rules` | 36 | The faults of every declaration of the program. |
| `ctors by type` | 44 | The constructors of each type, in the order of their numbers: read once, so that a rule of one type reads its own constructors and not those of the program. |
| `ctor grouped` | 47 | A constructor put in the group of its type; a symbol that is no constructor is left out. |
| `members by union` | 53 | The members of each union: a constructor of the union that holds a type is one. |
| `member put` | 56 | Adds a member and its first parameter type to the list of its owning union. |
| `union faults` | 64 | The faults of one union: parameters, members with parameters, a member that holds the union itself, and shared constructors. |
| `said at` | 67 | A type-error diagnostic at the place of an expression. |
| `union params` | 71 | A union has no type parameter: a value of it is a value of one of its members. |
| `members with params` | 78 | A member is a type with no parameter: the union could not say which type it holds. |
| `member with params` | 81 | A fault when a union member is a type that takes parameters. |
| `holds itself` | 87 | A union that holds itself through its members has no value: said once for each way round, at the union of it declared first. |
| `RoundsMet` | 95 | The walk of the unions through their members: the unions on the way to the one it is at, the last first; where it stands with each union met; and the ways round found, by the union each is said at. A union is entered once and each member followed once, however many ways lead to it. |
| `UnionMet` | 97 | Where the walk stands with a union: on the way to the one it is at, or walked whole. |
| `union rounds` | 99 | The ways round of the unions that hold themselves, each under the union it is said at: one walk of all the unions. |
| `union entered` | 103 | A union met again on the way to itself closes a way round. |
| `member entered` | 112 | The walk goes on to the type of a member when that is a union. |
| `way since` | 118 | The unions of the way from t on, in their order. |
| `round put` | 125 | A way round under the least of its unions, the one declared first, from it back to it. |
| `split at least` | 132 | A way cut before its least union: what stands before it, and it with the rest. |
| `constructors shared` | 140 | Two constructors a value of the union may be in, of one name and one number of fields: a value keeps only these, so the two could not be told apart (FR-COMP-045 point 6). |
| `ctors standing` | 148 | The constructors a head of the union stands for, each with the type that declares it: itself, or, for a type held whole, those of that type. |
| `own ctors` | 154 | The constructors of a type that are no member, each with that type. |
| `ctor under name` | 158 | The constructors met by what a value of them shows: the name, and the number of fields. |
| `shown as` | 163 | The name of a constructor with its number of fields, the key of `ctor under name`. |
| `member type` | 167 | The type a member holds, when `k` is a member. |
| `shared with` | 175 | A constructor and one after it of the same name and number of fields, declared by another type. |
| `shared of` | 180 | The diagnostic of a constructor and another of its name and number of fields; none when no other is met |
| `fields of` | 186 | The number of fields of a constructor, from its signature. |
| `members untold` | 194 | A member of a type with no constructor of the program that no test tells (a tensor's `U8`, a type of the runtime): a value of it could not be told from those of another member. A union with one head only tells nothing, so it may hold one. |
| `clauseless rules` | 202 | A function the program declares with its signature and no clause below it: its match has no arm. |
| `clauseless` | 205 | A fault when a function has its signature but no clause. |
| `opaque rules` | 245 | A constructor or a field of an opaque type, used by a function of another module; an `expand type` of it declared in another module. |
| `expanded outside` | 250 | The faults of every expansion of an opaque type outside its module. |
| `expanded here` | 253 | A visibility fault when one constructor expands an opaque type that is private to another module. |
| `refused expansion` | 260 | A constructor `k` of the type `t` that an `expand type` of another module adds to an opaque type: refused, so no other rule counts it among the constructors of the type. |
| `opaque module` | 266 | The module of an opaque type, when the type is opaque. |
| `private owner` | 274 | The opaque type that owns a constructor or a field, with its module, when the function is in another module. |
| `opaque use` | 282 | The faults of one expression that uses a member of an opaque type from outside its module. |
| `member use` | 319 | A visibility fault when a symbol is a member of an opaque type that is private to another module. |
| `member kind` | 324 | The word for a member: field or constructor. |
| `pat sites` | 329 | A constructor of an opaque type written in a pattern of another module. |
| `pat use` | 332 | The visibility fault of one pattern that uses a member of an opaque type; `pat sites` walks the parts with `p sites`. |

## `lib/front/check/equations.ridgun` (1050 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Known` | 37 | What stage 5 reads of the symbols: the signatures; the type symbols of lists and tensors; the types `Bool`, `String`, `Int` and `()`; the types a literal with digits may be, and with a point; each element type of a tensor that is read as another, with it (a whole number is read as `Int`); the agent forms; for each type with constructors, which of its parameters follow a member (ADR-0039 rule 4); for each kind of quota whose value is made of two constructors, the constructors of those names (`scope wraps`); the rows of the built-in that lists the elements of a tensor (`elements listed`); the members of each union, by the union; the types some member holds; how each map of the registry maps (`kn_maps`); what it says where two built-in types meet. |
| `UnionMembers` | 41 | The members of a union: the one that holds each type, by the number of the type; those that hold a union; and all of them, in the order they are declared. |
| type `Want` | 44 | What the place of a node asks (11 §2): the result of a function, a declared place, nothing. |
| type `Algebra` | 56 | Under the value of a left side with letters, with the letters of the result; under an operand of `@`, with none; or out of it. What each letter of a read is follows from it: a letter alone is an index under the algebra and names nothing out of it, a letter that names a local is a name read out of it. One walk of N decides it, and stage 5 writes it once into each read of T (`TERead`): its equations ask it before the solution, where a left side with letters holds the algebra when its value may be a tensor, and T asks it after, when its value is one (`meant`); stage 6 reads the read and decides nothing of it. The value of a write at letters stands under those letters (`written algebra`). The algebra goes down through what makes the value (calls, widths, the value written at places); the tensor read, the values inside a place, and every other node are out of it. |
| `read algebras` | 58 | Where each read stands for the algebra of indices (FR-COMP-010 point 2), by its node: under the value of a left side with letters, with the letters of the result; under an operand of `@`, with none; or out of it. One walk of N; stage 5 asks it before the solution and writes it into each read of T after it. |
| `algebra put` | 61 | — |
| `written algebra` | 75 | Where the value of a write at letters stands: under those letters, as that of a tensor made with them; the value of any other write, where the write stands (FINDINGS E544). |
| `operand algebra` | 82 | An operand of `@` stands under the algebra: under that of its product when it has one, else with no letters of a result. |
| `algebra at` | 87 | — |
| `names nothing` | 95 | A read out of the algebra with a letter alone that names nothing: of the type of an error, nothing said of it at stage 5. |
| `lone letter` | 100 | — |
| `node type` | 109 | The type of a node: the type variable of its place, and for a variable read the one of its local, for they are one unknown. |
| `local type` | 114 | The type variable that stands for the type of a local. |
| `all pats` | 119 | The patterns of a node, numbered from 1 in the order of the walk, each before its parts: every pattern (`all pats`), and the patterns the node binds with their numbers (`top pats`). |
| `top pats` | 122 | The patterns a node binds directly, numbered from 1. |
| `bound pats` | 125 | The patterns a node binds: parameters of a lambda, the pattern of a let, the arm patterns of a match, or the binds of a parallel block. |
| `numbered pats` | 155 | Each pattern of a list with its number, from k in order. |
| `with numbers` | 160 | Patterns side by side, the first numbered k, each after all the parts of the one before. |
| `pat size` | 164 | The number of patterns in a pattern, counting itself and all its parts. |
| `numbered type` | 167 | The type variable of a numbered pattern within a node. |
| `numbered place` | 170 | The place in the equations of a numbered pattern within a node. |
| `row sigs` | 175 | The signatures of a symbol: of its row, or each type the registry writes for it. |
| `callee syms of` | 180 | The symbols a callee may be. |
| `candidates` | 187 | The candidates of a callee at place (n, k) with `argc` operands: each signature of each symbol, its variables made unknowns of the place, numbered one after another so no two candidates share one. |
| `callee sigs` | 191 | Each signature a callee may be of, with its symbol. |
| `sym sigs` | 194 | The signatures of a symbol, each paired with the symbol, its result as `result decided` gives it. |
| `result decided` | 201 | A size variable of a result that no parameter writes is decided by the function when it runs: at a call it is a size known at run (FR-COMP-010 point 1, A187); a row whose result size stage 5 states from the call (`result stated`) keeps it an unknown the call fixes. |
| `result stated` | 206 | Whether stage 5 states the result size of a row from the call: a group a list makes (`kn_sized_by`, `picked size`) or a group seen at another width (`kn_regroups`, `Regroup`); A188. |
| `made candidates` | 209 | Builds a candidate for every signature, giving each its own range of variable numbers. |
| `forms at` | 215 | The ways a declaration takes argc operands: all its parameters; fewer, a function of the rest (FR-COMP-014); one operand for several parameters, their tuple or the first of them. |
| `partial of` | 223 | The candidate that takes only the first given number of arguments and returns a function of the rest. |
| `candidate at` | 226 | The candidate for one signature: its parameters, rest, result and sets with the variables put in place, and a packed rest when the rest is a variable. |
| `callee sized` | 242 | The result of a signature with each size variable no parameter writes a size known at run. |
| `dim decided` | 250 | — |
| `dim var in` | 257 | Whether size variable j is written among the dimensions of a type. |
| `packed rest` | 267 | A variable a rest is written as stands for the operands it takes, packed as a message is: of one, its type; of several, their tuple; of none, `()` (FR-COMP-009 point 2: `ask r 7`, `echo a b`). |
| `inst replaced` | 271 | Replaces a metavariable in an instance by a type, when the instance is a type. |
| `meta replaced` | 276 | A type with an unknown of it replaced by a type. |
| `inst at` | 289 | Variable j as the unknown it became: a size when the signature writes it only among dimensions. |
| `set at` | 294 | The variable of a set and the types of its members, put in place. |
| `maybe put` | 297 | Puts the variables in place in an optional type. |
| `rest types` | 303 | The type of each operand the rest takes: an unknown of its own when the rest's type is a variable; else the rest's type, one for each. |
| `var as type` | 311 | Whether variable j is written as a type, not only as a size. |
| `put vars` | 323 | A type of a signature with its variables made the unknowns of the candidate. |
| `put dim` | 334 | Puts the variables in place in a dimension: a variable becomes a metavariable, other dimensions stay. |
| `operand types` | 342 | The type each operand is wanted as by a candidate: its parameters, then the rest; one tuple of the parameters when one operand stands for several (`Spread`). Nothing when the count does not fit. |
| `signature equations` | 353 | Each parameter's local is its parameter type; a last parameter that takes the rest is a list of it. |
| `body sig` | 361 | The signature as the body sees it: each variable a type written alone made is an unknown of the body (`OfAlone`), for that type stands for any value of it (FR-COMP-013 point 1, ASSUMPTIONS A128); every variable the signature writes is a `TVar`, fixed (05). |
| `body alone` | 367 | The variables of types written alone in the function's signature. |
| `alone key` | 372 | The key of a pair of a key and a flag. |
| `alone vars` | 375 | The variables of a signature that have no name in its written form, as a map. |
| `alone if unnamed` | 380 | Adds a variable to the map when it is not named. |
| `alone opened` | 385 | A signature whose unnamed variables are replaced by their own metavariables. |
| `alone rest` | 388 | Replaces the unnamed variables in an optional type. |
| `alone put` | 392 | Replaces the unnamed variables in a type, at every level. |
| `alone dim` | 404 | Replaces an unnamed dimension variable by its own metavariable. |
| `fn sig` | 412 | The signature of a function when it has exactly one, none otherwise. |
| `param equations` | 417 | The equations that tie each parameter local to its type from the signature; a last local takes the list of the rest type. |
| `sig result` | 425 | What the body of a function is wanted as: its result. |
| `kid wants` | 437 | In the order of `n kids`: the value parts get the node's own want; an operand of a call with one candidate gets that parameter; the body of a lambda wanted as a function gets `Returned` its result; a condition `Bool`; an index, a size and the setting of a scope `Int`; the value of a field of a record built the field's type; every other part is `Free`. |
| `call wants` | 467 | — |
| `one call wants` | 473 | An operand of a call with one candidate gets that parameter; else nothing is wanted of it. |
| `callee cands` | 484 | The candidates of a call of one signature, the only one that hands its parameters down: a call of several has its candidates made once, where its constraint is first met. An agent form has none: its rule reads its operands. |
| `lambda want` | 491 | What the body of a lambda is wanted to return, from the wanted function type. |
| `arm wants` | 496 | What the parts of an arm are wanted to be: a Bool for its condition when it has one, then the wanted result. |
| `axis wants` | 500 | The wants of the parts of every axis. |
| `axis want` | 503 | The wants of the parts of one axis: free for each index or bound that is written. |
| `tensor wants` | 509 | What each part of a tensor form is wanted to be: free for a literal, Int for sizes, and the stored type for the filling value. |
| `stored as` | 517 | The number a value stored in a tensor of an element type is given as: `Int` for a whole number of any width (FR-COMP-031 point 4), else the element type itself. |
| `stored one` | 520 | The stored type paired with an element type when it matches, otherwise the accumulator. |
| `owner sym` | 525 | The union that owns a symbol, if any. |
| `value equations` | 531 | A node with value parts: equal to what is wanted, or, when nothing is, to each value part. A node with none and wanted: a value of its type where the type wanted is asked. |
| `mutable equations` | 543 | A local that is set holds several values, the first and each one set: its type is where they meet. One never set again is its one value. |
| `mutable given` | 546 | — |
| `may mean` | 553 | The nodes a node may stand for: the two readings of one the types decide, else the node itself. |
| `mutable equation` | 558 | — |
| `kind equations` | 563 | The equations of one node by its kind: literals, names, calls, lambdas, lets, matches, tuples, lists, records, tensors, scopes and the rest. |
| `scope equations` | 600 | A quota whose value is made of two constructors: the one that holds the body's value, and the one with nothing (ASSUMPTIONS A127). |
| `wraps kind` | 607 | The scope kind of a triple of a kind and two callees. |
| `scope body want` | 610 | What the body of a scope is wanted to be: the same want for plain scopes, free for scopes that wrap. |
| `literal equations` | 615 | The equations of a literal: a whole or a real number, a character or a string. |
| `map asked` | 627 | A call of a map that has its collection, its function and what it folds from among its operands: it waits on whether the collection is a tensor. Nothing for any other call, which is a choice of its declarations. |
| `map makes` | 635 | What a map makes, by its row; nothing for a fold whose call has no first value. |
| `call equations` | 643 | — |
| `what gave` | 654 | What gives the function of an application. | 1.1.68.165 |
| `call asks` | 659 | How a call asks its callee: as an operation on elements when one of its operands is read at letters. | 1.1.68.175 |
| `operation reads` | 664 | The reads at letters an operation on elements takes (`letter reads`); none of any other call. |
| `reads taken` | 669 | — |
| `is scalar` | 674 | Whether a call may be of an operation on elements: a row of the table of scalar operations. |
| `offer opened` | 683 | An offer read, when it is first met: the choice of its candidates, written for its place. The offers of a function are met one after the other, each narrowed to the one that fits as soon as its operands tell, so few are written at once. An operation on elements read at letters gives a tensor of the shape of its operands, which its row does not hold: the shape is an unknown of the node (`RankMeta`, one for all its rows), told by `OnLetters`. |
| `shape told` | 693 | The result of a row with the unknown of the node for its shape, when the row writes none. |
| `operation sized` | 698 | The constraint that tells that shape from the operands (`OnLetters`). |
| `map of` | 704 | The map of the registry a callee is, with its `Mapping`, if it is one. |
| `marks of` | 712 | Which axes kept of the collection of a map are gone along: of a subscript, each but those written after `arg` (FR-COMP-010 point 3); none is said of a collection with no subscript, nor of a diagonal, which is a tensor of its own. |
| `axis gone` | 743 | One axis of the collection of a map: none for an index; gone along for `*`, a range or a running letter; not for a place left empty. |
| `value letters` | 755 | The letters of the axes of the value of a left side with letters, in their order (FR-COMP-010 point 2): of a read, those of the axes it keeps; of an operation, those of its read with the most letters, whose axes an element-wise expression has (FR-COMP-031 point 2); none for another value, or a read that keeps an axis with no letter. |
| `lettered reads` | 762 | The letters of every read at its letters that makes a value: under an operation and a width; a read is a leaf. |
| `lettered here` | 766 | The letters of a read at its letters. |
| `lettered kids` | 774 | The nodes under a node that make its value, where reads at letters are looked for: the operands of an operation, a width, and the tensor meaning of a name a left side with letters binds (the one kept when its value is a tensor, the only case its letters are read in); a read is a leaf. |
| `longest of` | 781 | — |
| `kept letters` | 787 | The letters of the axes a read keeps, when each has one, each once. |
| `letter reads` | 802 | The reads at letters a value makes, each with its letters and its type, through the operations on elements it is made of: the axes read at one letter have one size (FR-COMP-031 point 2), and a read has the type of its tensor before any operation on it is solved, so the sizes of its letters do not wait for the order the constraints are solved in. Those of every node of a function are found once, from the leaves up, and an operation holds those of its operands as they are (`LettersOf`), so a call nested n deep costs n, not n times n. |
| `reads under` | 807 | The reads at letters of every node of e, put into the table after those of the nodes under it; a node that makes none has no row. |
| `reads made` | 815 | The reads at letters node v makes, from those of the nodes under it. |
| `operand reads` | 826 | The reads at letters of node v, found by `letter reads`. |
| `write access` | 833 | How a write takes its value. A value at letters written at letters is a tensor whose axes are its own letters, in their order, which need not be those of the write (`a_ij = b_ji`): the write joins its element only, and its sizes are joined by letter (`write sized`). Any other value is joined whole. |
| `write sized` | 841 | A write at letters of a value at letters: the tensor written and the value have the sizes of their letters as the operands of one operation; the write gives unit, so no type is given sizes. |
| `letters of axes` | 847 | The letter of each axis of a read, when every axis is kept by one. |
| `whole of` | 858 | The whole tensor the collection of a map is read from: the tensor of a subscript that names each letter once, else itself. |
| `picked size` | 867 | A group picked by positions written in a list has as many elements as the list: its size is the one fact of the type that the node holds and the row does not. The element is the unknown of slot 1 of the call, a slot no candidate of a call takes. |
| `picked by` | 871 | The size equation for a call to a symbol that picks its argument list, when the argument is a literal list. |
| `picked from` | 876 | The equation that gives a node the tensor type of the literal list in its argument, sized by its length. |
| `regrouped size` | 882 | A group seen at another width (`group conversions`) keeps the bytes of the group it takes: the size of the group it gives is said once that of its argument is known (`Regroup`). |
| `maker of` | 887 | The agent form a callee is, if it is one. |
| `maker is` | 891 | Keeps a maker when its symbol is the given one, otherwise the accumulator. |
| `one or many` | 896 | Whether a choice has one candidate (the wanted type fits) or several (a member of them). |
| `field syms` | 900 | The symbols a field reference may be. |
| `way equations` | 907 | The patterns of each way to take an arm, side by side, each of the type of its scrutinee, the scrutinees taken again for each way; one pattern over several scrutinees is of the tuple of them (the binding of a sequence, `(s)`); a condition is wanted as `Bool` above. |
| `arm scrutinees` | 913 | The types of the matched expressions of a match, joined as one tuple when the first pattern stands for several. |
| `pair arm` | 918 | The equations that tie each numbered pattern to the type of its matched expression. |
| `pair binds` | 923 | The pattern of each `//` line is of the type of its value. |
| `update equations` | 929 | Each field changed is one of the fields its name may be, of the record's type; the choice is at place j of the node, unknown 0, for field j counted from 1. |
| `list equations` | 934 | The elements of a list are of one type, unknown 0 of the node. |
| `read equations` | 943 | A tensor read along its axes: the tensor has a dimension for each axis written (`axis dims`: one unknown size for each of a list, unknown j of the node for the j-th, from 1) and elements of unknown type, unknown 0; what the read gives is decided by the types of its indices (`Read`). `t_` keeps every axis: the value is the tensor. A write is a read whose value is the one written. |
| `write equations` | 946 | — |
| `access equations` | 949 | The equations of a read or a write of a tensor at indices: the shape of the whole, the indices and the ranges. |
| `axis dims` | 956 | A fresh dimension metavariable for every axis. |
| `size made` | 962 | The size of an axis of a tensor made: the number written, else a size known when the program runs, which no type joined to it makes known. |
| `indices of` | 968 | The index of every axis: the type of the expression for a position; for an axis kept whole, nothing of its own (the axis it reads gives its size, `axes left`); for a range, its own size (`range size`). |
| `index joined` | 974 | The indices so far, the last first, and the place of the axis each letter kept first, with one axis more. | 1.1.68.165 |
| `index of axis` | 986 | What one axis is taken at. | 1.1.68.165 |
| `index again` | 994 | An index kept by a letter that keeps the axis at place k already. | 1.1.68.165 |
| `kept letter` | 1000 | The letter an axis is kept by. | 1.1.68.165 |
| `kept again` | 1007 | Whether a letter keeps two axes of a read or a write. | 1.1.68.165 |
| `range size` | 1015 | The size of the axis a range keeps: b - a when both ends are numbers written, else a size known when the program runs; never the size of the axis it reads (FR-COMP-010 point 2; FINDINGS E538). |
| `range equations` | 1021 | The ends of a range are numbers. |
| `range equation` | 1024 | The equations that make the bounds of a range of an axis Int. |
| `tensor equations` | 1032 | A tensor made: a literal of the sizes written, its parts its elements of one type; zeros or a value filling a tensor of the element type written, one unknown size for each size given. |
| `node pat equations` | 1047 | For each pattern of a node, the rule of its kind; a constructor pattern chooses its constructor as a call does, its parts equal to the parameters. A constructor or a literal may be of a member of the type matched (ADR-0039 rule 5); a literal's own type is unknown 0 of its place. A shape pattern takes a tensor of its elements of any number of dimensions, for it chooses by them when the program runs (FR-COMP-020: clauses by rank); its sizes are numbers. |
| `names bound` | 1054 | The patterns of a node, each with whether it is the first that binds its local; and those that bind it again, with the local: a name that several patterns joined by `or` give is one local. |
| `name counted` | 1059 | — |
| `same name equations` | 1067 | A name that several patterns joined by `or` give has one type (FR-COMP-038, several patterns for one result, point 4). They come after the equations of every node, so what is said is the name, when the pattern itself has the type of its value. |
| `names again` | 1070 | — |
| `n pat local` | 1076 | The local a pattern binds itself. |
| `as type` | 1095 | The type of the local of an `As` at place k: the value matched; for a shape pattern (place k + 1), a tensor of its kind and elements whose rank is the number of sizes the pattern writes, each an unknown size of its own (`rank sizes`). |
| `rank sizes` | 1101 | One unknown size (`DimMeta`, `Within n k j`) for each size a shape pattern at place k writes. |
| `pat equations` | 1106 | The equations of one numbered pattern: wildcards, names, literals, constructors, tuples, lists, as-patterns, tensors and errors. |
| `local equation` | 1130 | What the first pattern that binds a local says of its type. |
| `cons equations` | 1134 | The equations of a head and tail pattern: the head is an element of the list type and the tail has the list type. |
| `node sites` | 1142 | Each place of a node and of its patterns, with the span written there, for the diagnostics, and its type, which must be known at the end (`free at`). A place a node asks for has the span of the node (`said at`). |
| `pat site` | 1145 | The place written and the type of one pattern, put in the table. |

## `lib/front/check/marks.ridgun` (336 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Marks` | 29 | The facts for one function: whether it acts, and whether it may wait. |
| type `Facts` | 32 | The facts for every function of the program, by its symbol. |
| type `CallGraph` | 36 | What the marks read of the program: the functions by their place in the graph, the place of each by its symbol, and the rows. |
| `no marks` | 38 | The marks of a function that does nothing: no act and no wait. |
| `program facts` | 42 | The marks of every function of the program, found component by component over the call graph. |
| `program graph` | 47 | — |
| `step waits` | 53 | For each node of f that makes an agent, whether its step may wait: the marks of the nodes of the step joined, by the rule of `node marks` (a function it names or calls, a row it calls). |
| `agent kinds` | 58 | — |
| `maker sym` | 61 | — |
| `steps waiting` | 66 | — |
| `node waits put` | 71 | — |
| `value marks` | 75 | What a value does where it runs: the marks of its nodes joined. |
| `places of symbols` | 79 | The place of each function by its symbol. |
| `place put` | 82 | Gives a function the next free place number and advances the counter. |
| `first of` | 85 | The first part of a pair. |
| `calls of` | 90 | The edges of the call graph from the function at place k: the functions of the program it calls, takes as a value, or calls in a closure it makes. |
| `callee place` | 95 | The place number of the function an expression calls or refers to, if it is a known one. |
| `component count` | 131 | How many marks are set for the functions of one component, by their places in the call graph: the measure that ends the settling. |
| `set count` | 134 | The size of the marks of the function at a place. |
| `set size` | 139 | The number of things a mark set records: one for each of acts and waits. |
| `bit of` | 142 | 1 for true and 0 for false. |
| `mark function` | 147 | The facts for the function at place k: what its own body does, joined with what it had. The places of the parameters (`param locals`) are read once, before the walk of the body. Why: read inside the function given to the walk, they were read again at each node, a fold over every arm each time, a square in the arms of a body (FINDINGS E476). |
| `facts for` | 158 | The marks of a symbol, or no marks when it has none. |
| `joined` | 163 | Two marks together: acts or waits when either does. |
| `node marks` | 169 | What one node of a body does by itself. A function value the build does not know (a call of a value, a local that holds a function) may act and may wait: the build proves a function does not wait, it never takes it as given. |
| `call marks` | 204 | A call: of a function of the program, its marks; of a row of the registry, its columns. |
| `taken marks` | 212 | A function taken as a value: it may be called where it goes, so its own marks count. |
| `idle lines` | 220 | A line of a block before its last one, with `-> ()` or without, that gives a value (not `()`): when nothing in it acts, it does nothing at all. |
| `as dropped` | 223 | The expression whose value a line throws away, if the expression is a sequence that starts with such a line. |
| `idle line` | 258 | A fault for a line that gives a value that nothing uses and does nothing else, unless it is an error, a unit value, or acts somewhere. |
| `untold lines` | 269 | A line, the last or not, with no `-> ()` after it, whose value is of a type the registry says a line does not leave with no word (`Result`). One that does nothing at all is said as that, for `-> ()` would not mend it: a line before the last by `idle lines`, the last one here, where the value goes because the function gives nothing. |
| `idle answer` | 277 | A last line whose value tells what failed and which does nothing. |
| `value let go` | 284 | The value a place that takes nothing lets go: the last line of a function that gives `()`, or of one of its arms. A group of `\|\|` lines that ends there leaves what its lines give, so the line is the group, whose lines may act. |
| `under let go` | 291 | The nodes under one, where other values are let go: what a group leaves is said once, of the group. |
| `untold line` | 297 | The one message of a line whose value tells what failed, when the line does something. |
| `untold text` | 304 | What it says: the call, the type, and the two ways to write the line. |
| `told ctors` | 311 | The constructors of a type whose value a line does not leave with no word, each once; none for any other type. The value of a group of `\|\|` lines is a tuple, one part for each line, and to leave it is to leave each part. |
| `type spelled` | 325 | The word by which the registry knows a type; none for one a source declares. |
| `as kept` | 331 | The line before another, whose value nothing takes; none where the program drops it (`-> ()`). |
| `line said` | 369 | The line as a diagnostic names it: by the name it calls as the program writes it in module k, with its module in front when it is of another (`tools.ping`). |
| `callee written` | 377 | The name of a callee as written, with its module in front when it is from another module. |
| `module dotted` | 386 | A name after the name of its module; the module of the registry and of the prelude has none. |
| `acts here` | 392 | Whether one node acts by itself: a call of what acts, a function that acts given as a value, a function held by a local, a call of a value, a write. |
| `is function` | 428 | A function the body cannot see: one held by a local, given to it or made by it, may be called where it goes. |
| `callee acts` | 432 | Whether calling a symbol does something besides computing a value: for a row of the registry when its row says it acts, or it is idempotent; otherwise its marks. |

## `lib/front/check/matrix.ridgun` (389 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Row` | 29 | A row: the patterns still to test, whether its arm has a condition (a condition takes nothing for cover: only an arm with none covers), the number of its arm, and where the arm was written, where a fault of the arm is said. |
| type `Head` | 36 | What a pattern tests first: a constructor with the number of its parts, a tuple of n, the two shapes of a list, a literal, a tensor of a rank (a tensor pattern that writes no size takes every tensor; a tensor type that writes its sizes has that one rank, FR-COMP-046 point 2). `HeadAmong`: a value of any of the constructors given, each with the number of its parts, of which the pattern reads no part (`TPAmong`): the rows of it stand under each of them. `HeadAmong`: a value of any of the constructors given, each with the number of its parts, of which the pattern reads no part (`TPAmong`): the rows of it stand under each of them. |
| type `Universe` | 40 | The values of a type: a closed set of heads, or an open one (literals, ranks of tensors, a variable of the signature) that only a row of names covers. |
| `CtorIs` | 44 | What a constructor is: a member of a union, with the type it holds, or a constructor with its number of parts. |
| type `Catalog` | 50 | What the matrix knows of the types of the program: the constructors each type declares (last first), each with what it is; the same by the number of the constructor; the type of lists; the types whose values one test tells whole, each with what tells it; and the heads of each type, worked out once from the rest (`catalog made`), for every pattern of the type reads them. |
| `TypeHeads` | 54 | The heads of a type, each with the number of its parts; the one that stands for a type held whole, by the number of that type; and whether the type has members. |
| type `Grouped` | 61 | The rows by the head of their first column: for each head the rows that have it with their places, the rows of a name with theirs, the heads in the order of the rows. Why: cover and the lowering take the rows of every head of a column in turn, and a walk of every row for each head cost n times n (FINDINGS E476); held by head, a column of n heads and n rows costs n log n. Why not a table rebuilt by each reader: `specialise` and `default` are the one place that reads a column (design 09, 12, 13), so the groups are made where they are read. |
| type `Witness` | 64 | A value no row takes, written as a pattern. |
| `plain pat` | 157 | ── Patterns by head ── A pattern written with members, or with a constructor a member reaches, as a pattern of the heads of the type matched, its parts so too. |
| `seated` | 171 | — |
| `seated among` | 182 | A plain pattern as a pattern of a union, hs the heads that stand for the types it holds. A member read by its constructors is the pattern of the value it holds; when that writes no head, it takes every head of the member's type (`TPAmong`). Any other member is the head that stands for its type. A constructor of a type one test tells whole (`True`) is read in the member that holds that type. |
| `seat of ctor` | 196 | The head that stands for a constructor: itself, or, for a member, the one of the type it holds. |
| `member with` | 205 | The head that stands for the type of constructor c, a type one test tells whole, with that type; none when c is of no such type. |
| `member seat` | 210 | The head that stands for a type one test tells whole, the first found. |
| `kind of heads` | 217 | What tells a value of any of these heads from the other values of its union. |
| `kind of type` | 227 | — |
| `head of` | 234 | The head a pattern shows: a literal, constructor, tuple, cons, empty list or rank, and none for names, wildcards and errors. |
| `arity of` | 249 | The number of parts a head has. |
| `pat parts` | 259 | The parts a pattern with this head gives, in order. |
| `any of` | 274 | A pattern that takes every value of a part. |
| `by head` | 278 | The rows of a column grouped once, in their order (`row put`). |
| `row put` | 282 | A row of several heads stands under each of them. |
| `row under` | 288 | — |
| `ctors of head` | 294 | The constructors a head stands for, each with its number of parts. |
| `heads among` | 304 | — |
| `HeadsAlike` | 311 | The heads of a column told as one: a head some row writes is alone; heads that rows only take among others are one as long as the same rows take them, so what goes on with one goes on with all. The first stands for them; the places of the rows that take them, none for a head a row writes. |
| `heads alike` | 313 | — |
| `led alike` | 321 | The heads the same rows take, told once: at the first of them. |
| `places before` | 327 | An order of lists of places, for the table of the heads by the rows that take them. |
| `head written` | 333 | Whether the pattern of some row of the column is the head itself. |
| `rows taking` | 336 | — |
| `rows of head` | 339 | — |
| `head held` | 343 | Whether a row of the column has the head, in log n. |
| `head before` | 347 | An order of the heads for the table of the groups: by kind (`head rank`), then by what each kind holds (`head within`). Why an order and not a key of numbers: a head holds a literal, a text or a real, which no number names without a table of its own. |
| `head rank` | 352 | The kind of a head, as a number. |
| `head within` | 362 | The order of two heads of one kind: a constructor by its symbol and its parts, a tuple or a rank by its number, a literal by `literal before`. |
| `literal before` | 369 | An order of the literals: by kind (`literal rank`), then by value (`literal within`). |
| `literal rank` | 374 | The kind of a literal, as a number. |
| `literal within` | 381 | The order of two literals of one kind. |
| `rows by place` | 390 | Two lists of rows with their places, each in the order of its places, as one in that order: the rows of a head and the rows of a name, as they were written. |
| `row of place` | 397 | The row of a row with its place. |
| `specialise` | 405 | ── Specialise and default ── The rows that go on when the first column holds the head: a row with that head gives its parts as new columns; a row of a name, or of several heads with this one, gives a name for each part; a row with another head stops. Only the rows of the head and the rows of a name are read, in the order of their places. |
| `row special` | 408 | The row for the specialised matrix of a head: parts open into columns when the head matches, a name turns into wildcards, other heads drop the row. |
| `parts unread` | 417 | A name for each part of a head, for a pattern that reads none of them. |
| `default rows` | 422 | The rows that go on when the first column holds a value no head of the column names: the rows of a name, without that column, read from the groups. |
| `row default` | 425 | The row for the default matrix: kept without its first column when it starts with a name or wildcard, dropped otherwise. |
| `part types` | 433 | The types of the parts of a head, read from the first row whose pattern is it; a head no row writes has its parts read by none. |
| `first head` | 438 | The head of the first pattern of a row, if any. |
| `universe` | 443 | The heads that make up a type: closed with all its constructors for lists, unions, tuples and fixed-rank tensors, open for every other type. |
| `leaves` | 71 | The constructors of a type, in the order they were declared; a member is one, of one part. |
| `catalog made` | 78 | The catalog of the constructors each type declares, the type of lists and the types one test tells whole. |
| `heads entered` | 86 | The heads of a type, after those of the unions its members hold: each is made once and read by every union over it. A type on the way has none yet, so a union that holds itself, which stage 6 refuses, ends. |
| `heads under` | 95 | The heads made of the union a constructor holds, when it holds one. |
| `variant heads` | 101 | The heads a constructor of a type gives it: those of the union it holds, else itself. |
| `head stands` | 110 | What a head stands for, by its number: the type a member holds, else the constructor itself. Two members of one type are one head. |
| `seat put` | 116 | A head that is a member stands for the type it holds. |
| `held in member` | 122 | The type a constructor holds, when it is a member of a union. |
| `holds value` | 128 | Whether a constructor is a member of a union, which holds a value of a type. |
| `ctor width` | 133 | The parts of a block of a constructor; the one value a member holds is its one part. |
| `opens in union` | 138 | Whether a union reads a type by its constructors: it has some, and no one test tells it whole. |
| `holds members` | 141 | — |
| `absent` | 460 | A head of a closed set that the column does not hold (`head held`); for an open set, a literal or a rank that no head of the column is. |
| `is literal head` | 470 | Whether a head is a literal. |
| `is rank head` | 479 | Whether a head is a tensor rank. |
| `absent literal` | 490 | A literal of the kind of those written that none of them is: the least whole number from 0, a text of letters `a` as long as none written. |
| `literal of` | 499 | The literal of a literal head, and 0 for any other head. |
| `int of` | 508 | The whole number of a head that is an Int literal, as a list of at most one. |
| `text of` | 513 | The text of a head that is a text or raw literal, as a list of at most one. |
| `numbers held` | 519 | The whole numbers written, put in a table. Why: `free number` looked each number up in a list, the square of the literals of a column. |
| `texts held` | 522 | The texts written, put in a table. |
| `free number` | 525 | The first whole number from the given one up that is not in the table. |
| `free text` | 530 | The text, with letters a added until it is not in the table. |
| `witness of head` | 536 | The value of a head with the values of its parts. |
| `witness text` | 551 | A value no row takes, as a pattern: a constructor with parts in parentheses, a tuple, the parts of a list joined by `:`, a tensor of a rank with `_` for its element and each dimension. A value in a member is written as the value it holds, the first constructor of the member's type when any of its values is (ADR-0039). |
| `tail text` | 563 | The text of a list witness written with colons between its parts. |
| `held witness` | 568 | What a member holds, when any value of it is missing: the first constructor of its type. |
| `literal written` | 577 | A literal written as source text. |
| `pattern written` | 587 | A pattern as it was written: a local by the name `local` gives it, a constructor with parts in parentheses when it stands inside another pattern, a tensor with `_` for its element and its name after it. |
| `tensor written` | 605 | A tensor pattern written as source text with its element pattern and type. |

## `lib/front/check/processors.ridgun` (285 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Groups` | 30 | The words of the elements of a group, as the symbols of their types, each with its bits. |
| `arch faults` | 32 | The faults of the processor operations of the program. |
| `group typed` | 37 | A word of the elements of a group as the symbol of its type, with its bits, when the program has the type. |
| `int type of` | 43 | The type of whole numbers, by the word the registry has for it. |
| `arch rule` | 48 | The faults of one function when it is a processor operation: its signature, its portable form, its variants and its instructions. |
| `operation said` | 54 | The words that name a processor operation in a message. |
| `signature faults` | 58 | A fault when a processor operation has a parameter that is not a group or an Int, or a result that is not a group. |
| `is operand` | 66 | A parameter: an `Int`, a group, or a table: a tensor of more than 64 elements, or of rows of 1 to 64 elements. |
| `is group shape` | 71 | Whether dimensions are a group: one dimension of at least one, or a table of groups of at most the most elements. |
| `is result` | 77 | A result: a group, or several side by side. |
| `group lanes` | 83 | The lanes of a group, a tensor of one axis of a word of groups: how many, and the bits of each. |
| `lane bits` | 90 | The bits of a lane of a tensor of a group element. |
| `is group element` | 96 | Whether a type is one of the element types of a group. |
| `variant faults` | 102 | The faults of a variant of a processor operation: an unknown processor, or a width that is not allowed; each held by `variant N of the function 'f'` (`variant held`, E407). |
| `variant held` | 108 | The holder of a fault of a variant: `variant N of the function 'f'`. |
| `placed variant` | 111 | The variant of a numbered variant. |
| `words said` | 115 | Words as a sentence says them: `a`, `a or b`, `a, b or c`. |
| `portable faults` | 124 | The clauses written without `on` are the operation on every processor: an operation whose clauses are all variants has none, and is said at its declaration (FR-COMP-034). |
| `instruction faults` | 163 | Each call of an instruction: outside every variant it is said; inside one, an instruction the processor of the variant has not is said, and so is each operand that is not an immediate and not a group of as many bytes as the instruction reads (FR-COMP-034 point 9). |
| `instruction fault` | 166 | A fault when a call is a processor instruction written outside every variant; inside one, the faults of `instruction held`. |
| `instruction held` | 208 | An instruction written in variant k: one the processor of the variant has, with its operands as it reads them, and, in a variant `by g`, a form for g groups at once, which the turn of g rows runs (FR-COMP-034 point 6; law 4: no silent limit, so a variant that could never run as written does not build). A variant for a word that names no processor is said by `variant faults`. |
| `operand fault` | 219 | A fault when operand j of an instruction is not an immediate and not a group of the bytes of its lanes, said at the operand, held by the variant. |
| `builtin of` | 227 | The built-in a symbol is the row of, if it is one. |
| `called instruction` | 232 | The processor instruction a symbol's row of the registry spells, if it is one. |
| `lack faults` | 240 | Each call or value of a built-in the target lacks, said at its place and held by the function it is written in: one inside a lambda is held by the function the lambda is written in. |
| `call lacked` | 243 | — |
| `row lacked` | 277 | — |
| `entry spelling` | 281 | The spelling of the entry a call of a row needs, by `written row name` (one home with the table of entries, E407), compared with what the target lacks (A148). |

**Why the operands of an instruction are checked (FR-COMP-034 point 9).** The definition of an instruction reads each operand as its lanes from the first element (back/gen/llvm, `instruction defined`): an operand of fewer bytes would be read past its end. So each operand that is not an immediate is a group of as many bytes as the lanes of the instruction, said at the operand and held by the variant (`operand fault`); the bytes of a group come from the rows of the widths of its elements (`group elements`). An immediate is typed `Int` by the row of the instruction (`operand word`, common/builtins). Not chosen: the size checked when the program runs (a fault that a build can say), the operands of every instruction declared as one type (the row would say what the lanes already say). The bytes of an operand are those its type says (`group bytes`): stage 5 gives each value of group code the size it has (see the size of a group, below, by `unify`). An operand whose type says no size (a group picked by positions held in a name, a tensor of any shape) is refused with its own text (law 5: the instruction would read past a group it cannot measure).

## `lib/front/check/captures.ridgun` (422 lines)

**Why where a function comes from is followed.** The type of a function does not say what it captured, so the safety rule of FR-COMP-037 (points 2 to 5) cannot be asked of types. The check used to read the shape of the argument: a lambda written there, or a name bound to one. A second name, a function that gives the lambda, a list that holds it or a parameter under another name passed it (E601). The sources of a value are one rule for each node of T, settled over the call graph, so no form of writing it is a case of its own.

**Why not the type.** A type that said what a function captured would be right too, and would change the language: every function type written today would have to say it.

**What is kept aside.** An element of a tensor, a `mut` field and what is given to a function not written there are not followed by name: when the program keeps aside, anywhere, a function that captured a value of a mutable type, every function read from there is taken as one. This refuses a program that keeps both kinds and hands one of the others to a thread; it never lets one pass.

| Function or type | Line | What it does |
|---|---|---|
| type `HeldFrom` | 32 | Where a function held by a value may come from. `CapturedHere`: it captured a value of a mutable type. `MakesOne`: it captured none, and a call of it gives one that did. `KeptAside`: read where names are not followed. `FromParam j applied caught`: what parameter j holds, or what a call of it gives when `applied`; `caught` when a function captured it, so that one of a mutable type counts. |
| type `Flow` | 35 | What a function gives, hands to another thread, and keeps aside. |
| type `Flows` | 39 | The flow of each function of the program by its symbol, and whether any of them keeps aside a function that captured a value of a mutable type: then one read from there may be it. |
| type `FlowKinds` | 42 | The rows, the types that hold a `mut` field, and the types that hold a function. |
| type `FlowEnv` | 46 | What the rules read of one function: the kinds of types, the flows of the program, the function, the sources of each of its locals, and the functions written as an argument, by their node. |
| `no flow` | 48 | — |
| `program flows` | 52 | — |
| `changes any` | 57 | — |
| `flows settled` | 60 | — |
| `flow kinds` | 65 | — |
| `carrying leaf` | 70 | — |
| `may carry` | 78 | Whether a value of a type may hold a function: one of a type that is a parameter may. |
| `changes held` | 81 | — |
| `component flow` | 84 | — |
| `flow at place` | 87 | — |
| `settled flow` | 94 | The flow of a function as far as it is known: a function not settled yet, or one the program does not write, has let nothing be seen. |
| `flow size` | 99 | — |
| `flow put` | 103 | The flow of the function at place k: what its body does, joined with what it had. |
| `function flow` | 110 | — |
| `flow joined` | 115 | — |
| `sources joined` | 118 | — |
| `sources over` | 121 | — |
| `flow env` | 127 | What each local may hold: each parameter itself, then what every place that binds a local gives it, until none is new. |
| `locals size` | 134 | — |
| `argued put` | 137 | — |
| `arguments of` | 140 | — |
| `local flowing` | 146 | — |
| `held here` | 152 | What a local may hold: one that was given nothing of a function holds none. |
| `pattern flowing` | 157 | — |
| `node flowing` | 163 | What a node gives to the locals it binds. A function written as an argument is given what the other arguments hold and what it gave before (`given to`); one written anywhere else, any parameter and what was kept aside. |
| `arguments flowing` | 175 | — |
| `argument flowing` | 178 | — |
| `given to` | 185 | What a function given as argument j may be given in its turn: what the other arguments hold, what a call of them gives, and what was kept aside. |
| `anything given` | 190 | — |
| `sources of` | 197 | — |
| `kind sources` | 205 | A name what it was given; a function what it captured; a call what its function gives; a choice what its arms give; an element and a `mut` field, what was kept aside too; any other node, what its parts hold. |
| `held as param` | 223 | A value of a type that is a parameter, read where names are not followed, came from a parameter of the function: nothing else has a value of that type. |
| `holds parameter` | 228 | — |
| `flow of` | 237 | — |
| `makes sources` | 241 | A function that gives a function which captured something. |
| `captured sources` | 247 | What a function written here captured: a local of a mutable type, or what a local holds. |
| `local captured` | 250 | — |
| `source caught` | 255 | — |
| `call sources` | 262 | What a call of the function a node gives may give: nothing when a value of what it gives, or a node that is no function, holds none. |
| `called sources` | 267 | — |
| `is from param` | 273 | — |
| `source applied` | 278 | What is given by a function of this source: one that captured a parameter may give the parameter. |
| `call given` | 287 | What a call gives: what its function gives, with the arguments in the place of the parameters; a row of the registry, what its arguments hold and what a call of them gives. |
| `is registry row` | 292 | — |
| `source given` | 298 | A source of a function called, seen by its caller. |
| `param held` | 305 | — |
| `type given` | 317 | The type of an argument, or of what a call of it gives. |
| `node flow` | 323 | — |
| `called flow` | 334 | — |
| `params given` | 343 | What a function of the program sends or keeps of its parameters: what it sends or keeps of its own is of that function, and is said there. |
| `handed arguments` | 346 | — |
| `row keeps` | 353 | A row that takes a function calls it with what its other arguments hold, and with what it gave before: kept aside when the function is not written there, where its parameters are given them. |
| `is unseen function` | 356 | — |
| `references flow` | 364 | A function of the program given as an argument sends and keeps what it is given there. |
| `argument flow` | 367 | — |
| `reference flow` | 372 | — |
| `given when` | 377 | — |
| `may change` | 384 | Whether a value of these sources may hold a function that captured a value of a mutable type. |
| `free locals` | 388 | The locals a tree reads and does not bind, each once. |
| `local read` | 393 | — |
| `bound in` | 397 | — |
| `node binds` | 400 | — |

## `lib/front/check/safety.ridgun` (205 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Safety` | 31 | What the rules read: the rows, the signatures, the flows (`captures`), the name of a symbol and the text of a type and of a local. |
| `thread faults` | 34 | The faults of the rules of mutable values and `idem ::` functions over the functions given, with the flows of every function of the program. |
| `function safety` | 41 | The faults of one function: its `idem ::` fault, then those of every node of its body. |
| `env asked` | 47 | — |
| `node safety` | 52 | The faults one node can have: a `mut` field written wrongly, a call handing a mutable value to another thread, or a parallel block with a branch that takes one or lines that wait in a cycle. |
| `field written` | 88 | The fault when a field set targets a field that is not `mut`, or one declared in another module. |
| `owner said` | 95 | The name of the type that declares a field, or `?` when unknown. |
| `crossing` | 104 | What a call hands to another thread: every argument of a row that crosses, its message of a row that sends one; of a function of the program, what it sends of its parameters. |
| `sent fault` | 109 | — |
| `named faults` | 116 | — |
| `named crossing` | 119 | — |
| `reference fault` | 124 | — |
| `param type` | 129 | The type of the parameter a source names, at the use of a function; the error type, of which nothing is said twice, where the type of the function has no such parameter. |
| `handed fault` | 137 | A value of a mutable type; else one that may hold a function that captured a value of such a type. |
| `captured said` | 145 | What the message names: the local given; the first local a function written there captured that is of a mutable type or may hold one; else what the call that gives the function is of. |
| `call said` | 155 | A call as it is written: the words of its declaration, or the word of a form of the language. |
| `local name` | 160 | The name of a local of a function, as the program writes it. |
| `branch taken` | 164 | The fault when the value of a line of a parallel block reads a local of a mutable type from outside, or one that may hold a function that captured such a value. |
| `par cycles` | 174 | A line waits for the lines whose names its value uses; lines that wait for each other in a cycle never start (12 §6, `par conflicts`): said once for each cycle, with the names its lines bind. The lines each line waits for and the names each binds are groups by the number of the line: a number that is no line has none. |
| `binder lines` | 182 | The line that binds each local, with the names of one more line. |
| `waited lines` | 186 | The lines whose names the value of a line reads, each once. |
| `in cycle` | 189 | Whether a group of lines that wait for each other is a cycle: several lines, or one that waits for itself. |
| `cycle said` | 194 | The diagnostic of one cycle of lines of a parallel block, naming the names those lines bind. |
| `idem rule` | 200 | The fault when an `idem ::` function takes or gives a value of a mutable type, or gives a function that captured one. |

**Why a step notes what it woke, and lists it later (`Wake`; FR-COMP-047; FINDINGS E757).** The solver chooses a declaration by trying each candidate on a copy of its solution, and leaves the copy. A try binds the unknown it asks about, which wakes every constraint that waits on it. With the constraints put under their nodes at once, each try cost as many steps as constraints waited, and n operators on one variable cost the square of n. A step now notes in constant time that all of an unknown woke; they are put under their nodes when one is taken, from the solution that was kept. The order they run in is the same: by node, then in the order they woke.

## `lib/front/check/solve.ridgun` (1560 lines)

| Function or type | Line | What it does |
|---|---|---|
| `constraint met` | 30 | One constraint, by its kind (shared by the first fold and each round). |
| `constraint solved` | 33 | — |
| `shape read` | 57 | The shapes a constraint takes from the types it reads. Where it gives a part of a type as it is, it is noted (`sv_shaped`): when the type comes down the part comes down with it. Where it makes another type of a shape, what the shape is now is kept: were it to say less at the end, what was made of it would say too much (`reads kept`). |
| `split type` | 66 | The type a constraint gives a part of as it is: what a function gives, a field of a record, an element of a list. |
| `listed element` | 75 | The type of the elements, when the type is a list. |
| `read shapes of` | 80 | — |
| `tensor taken` | 101 | The tensor an operation on elements takes itself; those under another operation are that one's. |
| `forked` | 109 | One rule, once the type is known: a tensor, or no tensor, each with what the fork holds; a type that stays unknown is said at the node when the function ends (`still waits`), never read as one of the two. |
| `fork asked` | 116 | The types of a fork asked in order, `open` those not known yet. |
| `fork nothing` | 133 | Of the type of no value: a local whose statement named none holds nothing, which is what a name may ask of it. |
| `asks nothing` | 138 | — |
| `fork unknown` | 142 | — |
| `fork result` | 148 | — |
| `fork tensor` | 156 | Of a tensor: a map along its axes; the value of a left side with letters with its axes in the order of the letters of the result; a name, its meaning as a tensor. |
| `fork other` | 164 | Of no tensor: the map of a list, whose operands no place told their types (`call wants`), so the choice relates them; the value as it is; a name, its meaning as no tensor. |
| `meaning taken` | 171 | The meaning kept: its constraints to solve, the places of its nodes, and what reading it said. |
| `meant` | 174 | — |
| `letters tensor` | 180 | A left side with letters whose value is a tensor: its dimensions in the order of the letters of the result; a value that reads no letters (`b_ji = f x`) is named as it is, a letter for each of its dimensions. |
| `dims ordered` | 190 | The dimensions of the result of a left side with letters: for each letter of the result, the size a read at that letter writes (FR-COMP-031 point 2), else that of the axis of the value at that letter; a letter the value does not give its axis by (a product, whose dimensions its type does not hold) and no read writes is a dimension the run knows. |
| `axis dim` | 197 | The size of the axis at a place: one the run knows when the value gives its letter no axis, or the type of the value does not hold that axis. |
| `read dim` | 202 | The size a read writes at a letter, else the one the value gives. |
| `map tensor` | 217 | A map of the registry (FR-COMP-010 point 3). The step is the tensor of the axes kept that are not gone along, or its element when every axis is; the function takes the step; a new tensor has the axes gone along, then those of what the function gives; a map in place gives the whole tensor it wrote, and its function gives the step or unit. A collection with no subscript is gone along at every axis; a subscript that leaves no axis to go along does not build: the step is then the whole tensor, which a function takes with no map (`f m_(3,)`). A fold is the same going along: its function takes the value so far, of the type of the first, and the step, and gives the next. A step that is an element is given as a read of it gives it (`read as`): one of `Tensor[U8]` is an `Int` (FR-COMP-031 point 4), so the function says nothing of the width, and a map waits for elements still unknown. A step that is an element is given as a read of it gives it (`read as`): one of `Tensor[U8]` is an `Int` (FR-COMP-031 point 4), so the function says nothing of the width, and a map waits for elements still unknown. A step that is an element is given as a read of it gives it (`read as`): one of `Tensor[U8]` is an `Int` (FR-COMP-031 point 4), so the function says nothing of the width, and a map waits for elements still unknown. |
| `axes mapped` | 233 | The axes of a collection gone along: its own; of a rank not known, one for each axis its subscript keeps. |
| `outer shape` | 237 | The shape of a map's result over those axes. |
| `shape inside` | 243 | The shape of a tensor of tensors: the axes of the outer, then those of the inner; of a rank not known when one of the two is. |
| `map function` | 248 | The type the function of a map takes and gives: the step, or the value so far and the step. |
| `gone along` | 255 | Which axes of n are gone along: every one with no subscript; else those marked, and none after. |
| `gone flag` | 259 | Whether an axis of a pair (gone along, size) is gone along. |
| `gone dim` | 262 | The size of an axis of a pair (gone along, size). |
| `map gives` | 267 | What the map gives, once what its function gives is known; a fold, the value of the type of its first, at once. |
| `map chosen` | 280 | The map recorded as the choice of its node: its symbol, the types of its operands and its result. |
| `narrow` | 291 | ── Choosing a declaration ── The candidates that fit the operands and the result, each tried and taken back. One: it is chosen. None: the constraint waits on the unknowns of the operands, so that what is said names their types; with none to wait on, said. Several: the constraint waits on the unknowns of the operands and the result; with none to wait on, said. An operand or a result that is an error was said where it was made: the choice says nothing more, and gives an error. A call of one declaration that takes as many operands chooses nothing: it is of that declaration, and what does not fit is said once, where it stands, by the operand or by the result (`sole declaration`). |
| `sole declaration` | 306 | The declaration of a name that has one, a constructor in a pattern too, when it takes as many operands as are given: those are told their types where they stand (`FitWanted`, `one call wants`) or related by the choice (`relate operands`), so what does not fit is said there. Of a name of several no operand can say it, so the choice does (`none fits`). |
| `other causes` | 317 | The candidates that say something else than `one`. In a pattern, two constructors that hold the same member of two unions say one thing of a value of a type known: it is of that member, whichever of the unions brings it (FR-COMP-045 point 5), so they are one candidate. Of a type not known yet they are not: one may be of a union the type has no part in. |
| `one member` | 322 | Whether two candidates are constructors that hold the same member, of one union or of two. |
| `first fitting` | 331 | The first of the candidates that fits, and those after it. Whether none, one or more than one fit is all a choice asks, so it stops at the second: a call tried before its operands are known, which every row fits, costs two tries and not one for each row. The whole list is made for the words of a diagnostic alone. |
| `waits on operands` | 337 | When no candidate fits, makes the constraint wait on the unknowns of the operands, or says that none fits when there are none. |
| `none fits` | 344 | No declaration fits: said once, with the candidates, the types found and the note of the two forms of a lambda when it applies; what the place gives is the type of an error, so nothing more is said of it. |
| `unfit text` | 351 | What is said when no declaration takes the arguments: the type an operator needs, where one type says all; else the types asked and the declarations there are. |
| `operand wanted` | 358 | An operator whose rows on single values take one type and no other, given a single value of another type: that type says all; the rows on tensors come of it. |
| `single other` | 367 | Whether t is known, is no tensor, and is another type than `one`. |
| `operator told` | 373 | The type the operator w needs, said; nothing for a declaration that is not an operator. |
| `operator word` | 378 | The word of an operator between its two operands; none of a declaration of another form. |
| `forms note` | 386 | The note of the two forms of a lambda when an operand of a function type meets a parameter of some candidate whose function takes one value where it takes several, or the other way. |
| `candidate notes` | 391 | The notes of one candidate, operand by operand. |
| `asked text` | 397 | What a place asks of a declaration: the types it takes, when it takes some, and what it gives. |
| `listed elements` | 404 | The built-in that lists the elements of a tensor gives a list of the elements as each is read. |
| `elements of` | 410 | Gives the list of the elements of a tensor as each is read; waits while the tensor or its element type is unknown, and says a fault for a value that is no tensor. |
| `fits` | 423 | Whether a candidate fits the operands and the result of a place, tried on a copy of the solution so nothing is kept. |
| `heads apart` | 439 | Whether no binding makes operand a one the parameter t takes: both have a head, the heads differ, and t is no union, whose members have heads of their own. It is asked of every operand before the first is joined: a head once known never changes, so a candidate it refuses would be refused by `operands fit`, after the tables of the solution were written for it (an operator on numbers has some forty rows, and the operands of a place fit one or two). |
| `result fit` | 446 | The result of a candidate is the node's; a pattern's may be of a member of the type matched. |
| `operands fit` | 457 | Each operand is of its parameter's type, or a value of a member where its union is the parameter. The operands of a type some union holds are related last, so what the others fix of a variable decides whether such an operand is that type or a member of it: no operand's place in the call decides it. |
| `operand pairs` | 462 | Each operand paired with the type of its parameter, in order. |
| `maybe then` | 466 | Applies a function to a present value, or gives nothing. |
| `operand fit` | 470 | Relates one operand to its parameter: the same type, a value of a member of it, or a flat tensor given for a table of rows; operands of held types are taken in the second pass. |
| `sets fit` | 480 | Whether every set a candidate states can still hold the type it is stated of. |
| `in set fits` | 488 | Whether a type may be one of a set: an unknown whose set shares a type with it, or a type with the head of one of it. |
| `chosen as` | 496 | The candidate chosen for place p: its result is the node's; its sets are stated; the operands are related to the parameters as the fit says; one tuple given for several parameters is spread. |
| `result as` | 505 | The candidate's result is the node's; a pattern's is a value of a member where the type matched is. |
| `set constraint` | 510 | The constraint that a type is one of a set, at a place. |
| `listed or none` | 513 | The types held, or none when there are none. |
| `spread at` | 520 | One operand given for several parameters is their tuple: spread, and equated with the tuple of their types where the choice is made (FINDINGS E328). |
| `relate operands` | 526 | Relates each operand of a chosen candidate to its parameter as its fit says: nothing, a member constraint, or an equation. |
| `narrow ref` | 533 | A name given as a value: the candidates whose function type is the value's. |
| `waits on` | 543 | A constraint that cannot act waits on each unknown it reads; with none, what it says is said. The text is worked out only then, by the function given (E584): a constraint waits many times for each time it has something to say. |
| `cands text` | 548 | The candidates as a diagnostic says them, joined by semicolons. |
| `cand text` | 552 | A declaration among the candidates, as the place that asks is said: what it takes and gives. |
| `read of` | 566 | The indices take the first axes of the tensor: each number its axis; a tensor of numbers gathers, its dimensions standing for the axis; a kept axis stays. The axes after the indices stay too (a row). Nothing left: the element, read as the number it is read as. Else a tensor of the same elements with the dimensions left. A tensor whose dimensions are not written has one for each index. A tensor or an index still unknown waits, on one at a time; a tensor never known is one of as many dimensions as indices (`open one`). |
| `no elements` | 583 | A value with no elements read or written at an index: said there, and what the place gives is the type of an error. |
| `list read` | 587 | A list read at one number gives its element; written, it takes one (spec, RMM: `xs[3] = a`). |
| `read in` | 591 | Reads or writes a tensor of known dimensions along its indices: checks their number and types and gives an element or a tensor of the dimensions left. |
| `access left` | 609 | A read or a write that still waits at the end on the elements of its tensor: their type is written nowhere (a parameter typed `Tensor`), and what the program does with an element depends on it, for the tensor does not carry it when the program runs (FR-COMP-020 point 7). |
| `elements left` | 620 | The fault for a read or write whose tensor element type is still unknown at the end, otherwise leaves the place undecided. |
| `access word` | 625 | The word for a tensor access in a diagnostic: reading or writing. |
| `tensor element` | 630 | The element type of a tensor type, the error type for any other. |
| `tensor dims` | 640 | The dimensions of a tensor type, none for any other type. |
| `shape unknown` | 651 | An index that is a tensor of no written shape (the value of an operator on tensors): the shape of what it reads is not known either. |
| `index axes` | 664 | Each index paired with the axis it takes, from the first axis on. |
| `size again` | 670 | The sizes of the axes kept by a letter that stood before, each under the place of the axis that letter kept first. |
| `size kept` | 676 | The size an axis is kept with: that of its range, else its own. |
| `axis sizes` | 681 | The sizes of the axes that go along with the one at place j, its own among them; none for one that no letter keeps first. |
| `axis joined` | 687 | An index with the one size of the axes that go along with it (`letter size`). |
| `axes left` | 695 | The dimensions the indices leave: an axis kept whole is the axis it reads, one kept by a range the size of its range, a tensor of numbers its own (FINDINGS E538). |
| `index unknowns` | 703 | The unknowns an index still waits on: those of its type when that is unknown. |
| `index type` | 710 | The type of an index taken at a value, none for a kept axis. |
| `index dims` | 716 | The dimensions an index of a type leaves: none for a number, those of a tensor of numbers. |
| `several of` | 732 | Several elements: their tensor; written, their tensor or one number for all, read as an element is; written by a value at letters, the kind and the element of their tensor on the value's own sizes, which are joined by letter (no tensor of no sizes made to stand for them). A value written still unknown waits. |
| `element read` | 749 | An element read: a whole number is read as `Int`; any other element as itself. An element still unknown waits. |
| `element met` | 755 | What an index reads is an element; what it writes is a value where one is wanted. |
| `read as` | 761 | The type an element of a given type is read as: the whole-number types as `Int`, any other as itself. |
| `read as one` | 764 | One step of `read as`: gives the type read as when the element is the one this row names, else what was found so far. |
| `widened` | 772 | A whole number at another width is of that type; a tensor of whole numbers, element by element, a tensor of that type with the same shape. A value still unknown waits. |
| `regrouped` | 789 | A conversion of widths keeps the bytes of the group it takes: a group of one axis gives its size to `group regrouped`; a value of a tensor of no rank written waits on the unknown that holds it (`then shape` binds it when a shape is said); an unknown value waits. |
| `group regrouped` | 803 | The group of one axis of size d at another width: of n lanes of a bits, n * a / b lanes of b bits; a size still unknown waits on its unknown, which the size said wakes (`dim bound`). |
| `on letters` | 816 | An operation on elements at letters (`OnLetters`, FR-COMP-031 point 2): once its result is known, of a row of the table of scalar operations when that is asked, and its operands are known, each letter has the size the operands of a size at it write (a choice not yet made is waited on at the node's place, which the choice wakes); two that differ are said at the node, and a result that writes no sizes has the sizes of its letters when each letter has one. The letters of every operand are letters of the one with the most, else the operands are whole tensors and nothing is said of the sizes. |
| `operated` | 826 | The operands of an operation at letters once each is known: their letters sized and the result shaped. |
| `letters gathered` | 832 | What several reads tell of their letters, with the first unknown a type of them still waits on. |
| `reads joined` | 835 | What the reads so far and one more operand tell together. |
| `first open` | 840 | — |
| `reads sized` | 846 | What the reads of one operand tell. Those under an operation are gathered once, when each has its type, and every operation above reads the answer. |
| `sizes settled` | 852 | Keeps what the reads under an operation tell by its node, when each of them has its type. |
| `axes read` | 858 | The size of each axis of a tensor read at letters, at its letter, each once; a size known at run tells nothing. |
| `axis resolved` | 863 | — |
| `sized axes` | 866 | — |
| `scalar chosen` | 870 | The row chosen at the node is one of the table of scalar operations, when that is asked. |
| `operand open` | 878 | What the type of an operand still waits on: its own unknown, or that of its shape. |
| `letters sized` | 886 | Gives an operation on elements its shape: an axis for each letter of the longest read, with its size; two numbers at one letter are said; no shape when a read has a letter that one has not. |
| `sizes resolved` | 896 | The sizes met at letters, an unknown the solver decided since read as its size. |
| `sizes at` | 899 | — |
| `shape operated` | 904 | The shape found, given to the result; a result written with a size or a rank the operands do not tell is refused, for nothing would check it. |
| `letter size` | 913 | The size of a letter, of those met at it: a number an operand writes, else what an operand has there, else a size known at run. |
| `rank open` | 920 | The unknown shape of a type that is a tensor, when it has one. |
| `letter clash` | 926 | Two sizes written as numbers at one letter that are not one: the first, and the first of the others that is not it. |
| `size number` | 933 | — |
| `numbered size` | 940 | The size number among sizes; a size known at run when none is. |
| `values met` | 950 | One type made of several values. While each is a tensor or not yet known, sizes are at stake: a value whose type is not known yet is held until it is, so that none is given the size of another it may not have (A187). Once each is known, or when one is of another type (no sizes to give), the type of each is joined to it at its own node, each meeting it by its sizes first, so the meet does not hang on their order. When nothing else acts, a meet still held is joined (`release held`). |
| `values joined` | 955 | — |
| `is unknown` | 960 | A type not known yet, and not one of a set of types (a literal's set holds no tensor). |
| `sizes at stake` | 967 | A type that may have sizes: a tensor, or a type not known yet. |
| `shape gained` | 975 | Whether the value keeps its own shape against the wanted type and is checked at that place when the program runs (`Sized`): a rank or a size the wanted type writes and its own does not. |
| `shape held` | 983 | The shape the value is joined with: its own where the wanted one is gained, else the wanted sizes. |
| `dim held` | 988 | — |
| `size gained` | 996 | A size the wanted type writes as a number and the value's type does not know: known at run, or a variable of the function. Two numbers are joined (equal, or no build), and so is an unknown of the solver, which the join decides. |
| `lane of` | 1003 | The bits of a lane of a group of elements of type t (`kn_lanes`). |
| `is whole` | 1009 | A whole number type: one a tensor's element of it is read as `Int` (`kn_reads`). |
| `read of type` | 1012 | The element type of a row of the table of reads. |
| `no width` | 1015 | The fault for a width given to a value that is no whole number nor a tensor of them. |
| `applied` | 1022 | Each argument is a value where its parameter is; as many as the parameters give the result; fewer, a function of the rest; more, the result applied to the rest. A function still unknown waits, and at the end of the function takes the arguments as its parameters (`release open`). |
| `held too` | 1038 | A constraint held is kept by its place, once, until the end of the function releases it or a binding of an unknown it waits on wakes it. |
| `waiting asked` | 1042 | A constraint posed where it cannot be met yet: held from the first, waiting on the types given. |
| `held on` | 1048 | Held, and waiting on every unknown of the types given: the binding of any of them wakes it. |
| `held off` | 1052 | A constraint woken is no longer held: the step it is given holds it again if it must still wait. |
| `given to no function` | 1059 | A value that is no function given arguments: the verdict waits while an argument is still unknown, for an argument of the error type says the fault is elsewhere (`apply left` at the end). |
| `apply left` | 1066 | An application still open at the end: on arguments of the error type nothing is said; a value that is no function is said; else the function given them is not known. |
| `no function` | 1073 | What the application gives is then of the error type: nothing more is said of it. |
| `no function text` | 1077 | The arguments a call was given over those its function takes are told by the name of the function. |
| `given so far` | 1084 | What gave the function of an application, once the function took m arguments more. |
| `applied to` | 1089 | A function of no parameter is called by `()`: the one argument it takes is the unit value. |
| `arguments at` | 1099 | Relates each argument of an application to its parameter as a member constraint. |
| `make agent` | 1108 | The step is a function. Of a step alone, the agent takes its parameters as one message and answers its result. With a first state, the first parameter is the state, which the first state is a value of, and the others are the message; what it answers is decided by the step's result. A sink answers nothing and keeps the state its step gives. |
| `step missing` | 1120 | The fault for an agent made of a value that is no function. |
| `agent of` | 1123 | — |
| `message packed` | 1133 | The runtime gives a step one message after its first `lead` parameters (the state): a step whose message is several parameters is given as one that opens the message into them (`Packs`). |
| `state twice` | 1140 | The runtime takes from a step with a state its new state and its reply, the two parts of what it gives: a step whose state is what it answers is given as one that gives its result twice. |
| `stateless agent` | 1149 | The type of an agent made of a step alone, or of a sink alone. |
| `stateful agent` | 1156 | With a state: the first state is a value where the state is; the message is the rest of the parameters. An agent of a step answers what `agent reply` decides; a sink's step gives the state. |
| `answered` | 1169 | One more constraint to solve, put beside those the state already wakes: the equation that made the agent's type may have woken some (a fork on whether a name holds a tensor), which stay. |
| `answers of` | 1176 | What an agent with a state answers, from its step's own type first: a step that gives the state answers it; one that gives the state and a reply answers the reply, whatever the state is. Then, with nothing left unknown, from the state it keeps. A step that gives neither does not build. |
| `second answer` | 1185 | Decides what an agent answers when its step gives a state and a reply, or says that the step gives neither. |
| `packed` | 1198 | The message of several parameters is their tuple; of one, that one; of none, `()`. |
| `field of` | 1206 | The record's type known: the field of that type among those the name may be, its type with the variables the type's arguments; an unknown record waits. |
| `sym index` | 1218 | The number of a symbol. |
| `field chosen` | 1221 | The field chosen for a place: in solving it records the field with its type from the record's arguments, and in T it reads that choice back, or the name written when none was made. |
| `own unknown` | 1234 | The unknown of place p for variable j of a type that gives it no argument: the field `jobs: [Job]` of `type Job A` is read as a `Job` of an unknown of the place it is read at, which its uses solve as any other. A field is read at a node, never at a local or a variable written alone. |
| `hold` | 1245 | The one place of unions and of dropping: relates a value to the type wanted, making a member a value of its union, dropping a value where `()` is wanted, or waiting while a type is unknown, else equating them. |
| `value held` | 1251 | — |
| `flat as rows` | 1270 | A tensor of one dimension where a table of rows of a written size is wanted: the rows of its elements in their order (FR-COMP-034 point 13; the program stops when it is not whole rows). The elements are one type. |
| `checked shape` | 1291 | The mark of that check at the place. |
| `part untold` | 1298 | Whether part of the type had is still unknown where the wanted one writes the shape of a tensor: the place waits, for made one now the unknown would take the shape wanted for its own. |
| `inputs met` | 1310 | What a function takes, made one with what the wanted type gives it, while what it gives waits. |
| `kept shapes` | 1321 | The shapes a type writes, asked when every type is known: the tensor itself is checked at run; one inside a list, a tuple, a function or a member of a union, whose shape its type does not tell, does not build. |
| `shapes lowered` | 1333 | What every place noted says once more, of types that may say less now. Each waits on the unknowns it reads, and a type that comes down wakes what reads it (`lowered to`), so a place is asked again only when something it reads has changed: the work is the places and the changes, never one by the other. |
| `lower awaited` | 1339 | A place noted waits on each unknown its types go through, as they are now. |
| `meta told` | 1343 | The unknown that holds a type: the one whose type comes down. |
| `told types` | 1347 | The types a constraint noted reads to say what is given at its places (`made one`, `values put`). |
| `PutAt` | 1358 | A type given where another is wanted, at a place. |
| `made one` | 1361 | The types a constraint noted makes one, as they are now: what is put at a place, and the place. |
| `flows to` | 1371 | — |
| `values put` | 1375 | The values a constraint noted puts at places, with the types wanted there now. |
| `params filled` | 1385 | The parameters n arguments fill, and what the function gives after them. |
| `after params` | 1391 | The same, for a function whose parameters are given. |
| `part at field` | 1400 | The type a field of a record has now, by the arguments of the type of the record. |
| `equal kept` | 1409 | A place that says a shape what is put there does not say: a function asked it of the place, and nothing checks it. |
| `given lower` | 1415 | What a place noted says once more, of types that may say less now. |
| `asks raised` | 1420 | — |
| `reads kept` | 1424 | What a constraint made of a shape that turned out not to be known. |
| `shape kept` | 1429 | That question at one place. |
| `value kept` | 1432 | — |
| `whole types` | 1442 | A value whose type leaves out its last parameters (what an agent keeps, FR-COMP-009 point 5), given where the type wanted knows them: nothing says that what the value has is what is wanted, so it does not build. A parameter the use leaves unknown asks nothing of it. |
| `whole type` | 1445 | — |
| `short type` | 1450 | — |
| `is open` | 1458 | — |
| `shape untold` | 1464 | Whether a tensor inside a value has a shape its type does not tell where the type wanted writes it; what a function takes goes the other way. |
| `tensor untold` | 1476 | The same of a part, which may be the tensor. |
| `maybe or` | 1481 | The value held, or a default when there is none. |
| `followed` | 1486 | What stands at the parameters of a type that follow a member (ADR-0039 rule 4). |
| `list follow pick` | 1491 | The elements of a list at the places a list of flags marks. |
| `follow flags` | 1496 | The flags telling which arguments of a type follow a member, none when it has none. |
| `PartPair` | 1501 | A part of a value beside the part wanted where it stands; `pp_follows`: a value of a member may stand there (ADR-0039 rule 4). |
| `parts beside` | 1505 | The parts of a value whose types are asked each by itself: through the arguments of a type that follow and through tuples, down to where no union is wanted. |
| `args beside` | 1512 | The same for the arguments of one type, each with whether it follows a member. |
| `parts flow` | 1520 | Whether the parts of the type given flow to the wanted one, so each may be of a member. In a pattern they flow the other way: a part of it is given the part of the value matched, so it is of that part's type, and the pattern that stands there says which member it takes. |
| `follows union` | 1524 | Whether a type is a union or has one where a value of a member may stand. |
| `part open` | 1532 | A part not known yet where a union is wanted: what is known of it later says whether it is the union or a member. Made the union now, `[f x]` would hold or not by which was read first. |
| `parts open` | 1535 | The parts of a value that are still open. |
| `part type` | 1539 | The type a part must be: the one the member holds, when it is of a member of the union wanted. |
| `part asked` | 1544 | A part asked: one of a union and its members when it is open, else the type it must be. |
| `parts held` | 1552 | Each part by itself; those still open wait, beside one another as a tuple, and the others are asked once. |
| `parts fit` | 1560 | The same tried: the solution with the parts made one, or nothing when one cannot be. |
| `part tried` | 1563 | The same for one part. |
| `is union` | 1568 | Whether a type, as bound so far, is a union. |
| `hold union` | 1581 | The wanted a union: the type had one of its members, through nested unions, is made a value of it; an unknown had is one of the union and its members, and waits; any other is equal. |
| `has members` | 1589 | Whether a type is a union with members. |
| `is held` | 1592 | Whether a type is a declared type that holds others. |
| `member types` | 1604 | The types the members of a union hold, the variables of the union its arguments, and through a member that is a union, the types its members hold; a union met again is not entered. |
| `reach types` | 1608 | The unions entered and the types met, the last first. |
| `reach type` | 1613 | A type a member holds put among those met, with what its members hold when it is a union. |
| `held of` | 1618 | The types a member holds, with the variables of the union taken as its arguments. |
| `member path` | 1628 | The members a value of type h is made a value of the union through, the inner first, with the type the innermost member holds; nothing when h is no member. A union that holds the type itself says it (`um_held`); else the unions it holds are asked, each entered once however many members lead to it. Which way is taken changes nothing: a value of a member is a value of the union as it is (ADR-0039 rule 5). |
| `WaySought` | 1634 | The search of the member that leads to a type: the unions entered, and the way once it is found. |
| `way sought` | 1636 | The search of the member that leads to a type in one union not entered before: the member that holds it, else the unions it holds. |
| `way ended` | 1645 | A way of one step: the member and the type it holds. |
| `way inside` | 1651 | The way on through member k, a union, when none was found before it. |
| `way longer` | 1658 | A way found with one more step, the outer union. |
| `release open` | 1665 | Every held `Member` whose wanted type is unknown becomes an equation: where no declared type is expected, the two must be one (ADR-0039 point 3). |
| `open one` | 1668 | At the end of a function, makes an open `Member` an equation, an open application a function of its arguments, and an open read an equation, keeping the rest held. |
| `release held` | 1681 | When nothing else acts, every held `Member` one of whose two types is still unknown makes them one: no union is made of the values that meet there; and every held `Meet` is joined. Which are made one is decided on the types as they stand before any is, so that the order of the members decides nothing; the others are held again. |
| `released` | 1684 | — |
| `had one` | 1704 | At the end of a function, makes a held `Member` whose type had is unknown take the type wanted, keeping the rest held. |
| `ranks untold` | 1716 | Shapes nothing told when nothing else acts are of a rank not known. |
| `rank untold` | 1719 | One of them. |
| `ranks waited` | 1725 | The shapes a read waits on: that of its tensor, those of its indices. |
| `default` | 1731 | The one default (ADR-0029 point 7): an unknown still in a set becomes the first type of its set (the registry and the literals write it first: `Int` for a number, `String` for a text of one character). |
| `defaulted one` | 1734 | Binds an unknown that still has a set to the first type of its set. |
| `leftover` | 1747 | What still waits is said at its place. A place whose whole type is still an unknown holds a value nothing types: it is said there once and becomes the type of an error. Any other unknown still free, inside the type of a place or in what a declaration's variable stands for, is the type of no value of the function, since a value is made at a place of its type (`[]`, `Nothing`, what an agent written `Agent In Out` keeps): it becomes `()` (ASSUMPTIONS A125). An unknown size becomes a size known when the program runs. |
| `unheld chosen` | 1758 | What a chosen declaration's variable stands for, when nothing fixes it: a type of no value, or a size known when the program runs. |
| `inst unheld` | 1761 | Settles what a variable of a chosen declaration stands for when nothing fixes it: a size becomes known when the program runs, a type is settled by its unknowns. |
| `unheld in` | 1766 | The unknowns and sizes left inside a type: of no value, and known when the program runs. |
| `unheld at` | 1771 | Settles the unknowns left inside the type of a place. |
| `left out` | 1774 | — |
| `still waits` | 1779 | A choice that still waits is said once at its place, as no declaration fitting or as several; what it gives is the type of an error. |
| `fork left` | 1802 | A node that waits still on whether a type is a tensor: a map, as a choice left open (no candidate that fits is said as such); the value of a left side with letters and a name it bound, said at the node. |
| `open choice` | 1811 | A choice still waiting at the end of a function: says no declaration fits, or that the types do not decide. |
| `undecided` | 1820 | A place still open at the end: what it gives rests on a fault said before when what it takes does, and nothing more is said; else the types here do not decide it. |
| `alone left` | 1828 | A variable of a type written alone that the body did not fix is that variable (ASSUMPTIONS A128). |
| `free at` | 1844 | Says that the type of a place whose whole type is still unknown is not determined, and makes it the error type. |
| `whole meta` | 1850 | The unknown a type is, when it is one. |
| `free sizes` | 1861 | The unknown sizes the tensors of a type still hold. |
| `sizes in` | 1864 | The unknown sizes of the tensors a type holds, at any depth. |
| `free ranks` | 1868 | The unknown shapes a type still holds. |
| `rank here` | 1871 | That of one tensor type. |
| `dims here` | 1876 | The unknown sizes of the dimensions of a tensor type itself. |
| `size meta` | 1887 | The unknown a dimension is, when it is one. |
| `run size` | 1893 | Binds an unknown size to a size known when the program runs. |
| `held left` | 1898 | A constraint held to the end: a member still open is the type wanted; an application whose verdict waited on its arguments is decided now; the others were decided where they were held. |

## `lib/front/check/strictness.ridgun` (296 lines)

| Function or type | Line | What it does |
|---|---|---|
| `loaded faults` | 37 | The strict rules of a file of S: its signatures, and the bodies of the clauses of each function. `marks`: the spellings of the marks of the program; `src`: the text of the file. |
| `writing faults` | 40 | The strict faults of the signatures and of the bodies of the clauses of a list of items. |
| `written body faults` | 43 | The strict faults of the clauses of one signature item, none for any other item. |
| `clause faults` | 53 | The strict faults of one clause: its lone choices and the alternatives that could be clauses. |
| `lone choices` | 68 | Each such choice of the body, at its place: alternatives when a pipe gives it its value, else a guard block. |
| `lone kind` | 73 | The places where choices a pipe takes start, from the pair the walk gives. |
| `lone faults` | 76 | A diagnostic for each choice of one line `otherwise`, in source order. |
| `lone fault` | 81 | The diagnostic of a lone `otherwise` choice, worded for alternatives after a pipe or for a guard block. |
| `lone seen` | 86 | The places of the choices of one line `otherwise`, and where the choices a pipe takes start. |
| `piped arms` | 97 | In a row, the first place of each choice written after a pipe. |
| `pipe mark` | 103 | Whether an expression is the mark of the pipe `->`. |
| `pipe target` | 108 | The start of the choices an expression gives, when it is written as choices. |
| `clause alternatives` | 116 | A clause whose body is alternatives on the tuple of its parameters, that the rule of front/meaning/alternatives can write as clauses: said once, at the body. |
| `lone names` | 126 | The names of parts each of which is a name written alone; nothing when one is not. |
| `as clauses fault` | 129 | The fault asking for a clause for each pattern, when the alternatives can be written as clauses. |
| `lhs parts` | 133 | The parts of the head of a clause, or the head alone when it is not a row. |
| `clause params` | 139 | The parts of the head of a clause in the places of the types of its template. |
| `param of` | 147 | A name written alone; `_` and any other part are none. |
| `tuple piped` | 154 | `(a, b) -> / …`: the elements of the tuple and the alternatives. |
| `tuple and arms` | 160 | Joins a tuple and its alternatives into one pair when both are present. |
| `parts of tuple` | 164 | The elements of an expression written as a tuple, none otherwise. |
| `spread on` | 170 | An alternative takes the tuple apart, element by element, or takes it whole (`otherwise`, `_`). |
| `pattern spread` | 175 | Whether a pattern takes the tuple apart in the given number of elements, or takes it whole. |
| `arm shapes` | 184 | The shape of each alternative (front/meaning/alternatives): a slot for each element, whether a condition guards it, and the words its condition and its result use (more words than names is safe: it only keeps alternatives as they are). A pattern of another form is numbered by its text: two alternatives that write it alike write equal values. |
| `in arm order` | 187 | The shapes of the alternatives in source order, dropping the texts seen. |
| `shape of arm` | 191 | One more shape, with the texts of the patterns of other forms met so far. |
| `arm shape` | 194 | The shape of one alternative: a slot for each element of its pattern, whether a condition guards it, and the words its condition and body use. |
| `pattern slots of` | 199 | The slots of a pattern: one for each element of a tuple pattern, or all wild when it is not a tuple. |
| `slots in order` | 204 | The slots built in source order, with the texts seen. |
| `slot written` | 207 | Adds the slot of one element of a pattern: wild, a name, or another form numbered by its text. |
| `words used` | 216 | The words written in some parts of S. |
| `item signature diags` | 220 | The diagnostics of the signatures among the items of a file. |
| `signature diags` | 231 | The strict faults of one signature: `_` in words of the name and the form of the results. |
| `fault at` | 236 | A type-error diagnostic at a span for the function of a given name. |
| `underscore diags` | 240 | Each word of the name written with `_`, at the word. |
| `result diags` | 254 | The results as written are types side by side; whether `Maybe (K, V)` is one type with its argument is known in stage 3. What the signature writes says two faults: one group of parentheses with something inside, alone; a tuple with commas, alone (the outputs written as one tuple). `=> ()` is the empty group, the type `()`; a tuple beside another type is a value of its own or an argument, in the first place as in any other. |
| `dropped values` | 264 | A line of a block before its last one that acts and gives a value (not `()`), with no `-> ()` after it: strict mode asks the program to say that it drops the value. A line that does not act is the error of point 2 (`idle lines`), which `-> ()` would not mend. A value every build asks a word for was said there (`untold lines`). |
| `left freely` | 269 | A call of a row with a form of its own for a value nothing takes (`lc_left`): a `send` whose reply nobody waits for says all it does as it is written (FR-COMP-009 point 2). |
| `row carried by` | 276 | — |
| `dropped value` | 282 | The fault when a line that acts gives a value that is not `()` and the program does not say it drops it. |

## `lib/front/check/tensors.ridgun` (679 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Kinds` | 39 | The symbols of the types the rules name, found once by their words, and the text of a type. |
| `tensor faults` | 41 | The tensor faults of every node of every function, with those of names written as subscripts. |
| `named types` | 46 | The symbols of the types a list of registry words names. |
| `function tensor faults` | 51 | The faults of the nodes of one function, each read with the nodes under which a node goes over elements, found once for the function (`over ids of`). |
| `tensor fault` | 54 | The tensor faults of one node: a made tensor, an element read, a call, or writes by lines of a parallel block. |
| `par write faults` | 91 | The elements the lines of a `//` write, after them and before the rest (stage 4, `writes before`): of a tensor of numbers only, until a rule makes two tasks that change one value safe (FR-COMP-020 point 11). |
| `par element fault` | 127 | The fault when a parallel block line writes elements into a tensor of non-numeric elements. |
| `is number` | 171 | Whether a type is a numeric type. |
| `is whole` | 175 | Whether a type is a whole-number type. |
| `may hold others` | 182 | Whether elements of this type may be others than those an operation takes: a variable of the function stands for any type, so what works over numbers does not take it (FR-COMP-020 point 7). A type stage 5 could not find is said there. |
| `has default` | 188 | A type whose values have a default: a number, a character, a text, a truth value, a list. |
| `is known` | 194 | A type known: not a variable of the function nor left unknown. |
| `form faults` | 201 | The faults of a tensor made: its dimensions, its default and its literal. |
| `made faults` | 213 | The fault of a `Tensor_GPU` whose elements are no numbers. |
| `said if` | 218 | A one-diagnostic list when the condition holds, none otherwise. |
| `default fault` | 222 | The fault when a tensor made without `with` has elements of a type without a default. |
| `literal fault` | 229 | The fault when a tensor literal holds elements that are not numbers. |
| `said at` | 236 | A type-error diagnostic at the place of an expression. |
| `read faults` | 240 | The faults of the axes of an element read. |
| `tensor place faults` | 245 | A tensor given as one place among several of a read or a write: refused, for the elements of a tensor give the places of a tensor of one axis only (FR-COMP-031 point 14). Why here: no stage after gives it a meaning, and its word is an address (FINDINGS E582). |
| `tensor place fault` | 250 | That fault of one place. |
| `index fault` | 259 | An axis taken at a tensor of indices takes them whole numbers. |
| `arg faults` | 276 | Every `arg` of a read is said at it, but those of the read that is the collection of a map; the kids of that read are read as any other (FR-COMP-010 point 3). |
| `arg told here` | 280 | The `arg` of the places of a read, each said at it. |
| `arg kids` | 287 | The nodes under a node where an `arg` is looked for: those of the collection of a map in place of the collection itself, every other one as it is. |
| `map collection` | 294 | The collection of a call of a map, when the call is one. |
| `arg said` | 332 | — |
| `index faults` | 346 | Each read of T says where it stands (`Algebra`, written once by stage 5): under the algebra a letter alone is an index, and a name of that word in scope does not build; every index the result lacks is summed with another operand of `@`; a letter given a value is no letter of the result. Out of it, `j=e` and `i=a..b` do not build, and a letter alone that names nothing is a name the scope does not have: the one fault said of it. |
| `index here` | 351 | The faults of the algebra a node has itself: the letters of a result, the places of a read or a write. |
| `letter ranges` | 363 | Each range a letter of a read goes over, with its letter and where the read stands. |
| `axis ranged` | 369 | The range of one axis kept by a letter. |
| `range clashes` | 377 | A letter is one index, so the ranges it goes over in one expression are one: each the same as those before it, `seen`, by ends that are a number or a name. |
| `same range` | 384 | Whether two ranges are written with the same ends. |
| `same end` | 388 | Whether two ends are one number or one name. |
| `diagonal in place` | 395 | A map that writes its results where it read them goes along a region of its tensor, whose axes are axes of the tensor: a diagonal is none. |
| `written again` | 401 | The letters of a list that stand before in it, each with where it is written again. |
| `diagonal faults` | 408 | A diagonal, read or written, is a loop, which goes over numbers (FR-COMP-031 point 17): a tensor of values has none. |
| `order fault` | 415 | A tensor of values is a value in another order of its axes only when it is one: a loop goes over numbers (FR-COMP-031), and the rows of a tensor of values are its own. |
| `place fault` | 429 | — |
| `letter word` | 447 | — |
| `unsummed faults` | 452 | Each index of a read of the value that the result lacks and that no two operands of a `@` share, said at its letter. |
| `unsummed fault` | 457 | — |
| `result faults` | 464 | Each letter of the result is an index of the value, once; a letter given a value is said as such, and a value that reads no letters is named as it is. |
| `indices read` | 473 | Each letter of an axis kept by a read that makes the value, with where it is written. |
| `read places` | 477 | The letters a read keeps, each once, with the place of the read. |
| `value makers` | 484 | The nodes that make the value of a node: the operands of an operation, a width, the body of a loop over letters; a read makes its value itself. |
| `axis index` | 491 | — |
| `named read` | 501 | The letters of the places of the reads that make the value written with a value or alone in scope. |
| `named places` | 505 | The letters of the places of a read written with a value or alone in scope. |
| `axis named` | 510 | — |
| `product operands` | 517 | The letters of each operand of each `@` that makes the value, an operand at a time. |
| `operands contracted` | 521 | The letters of each operand of an `@`, an operand at a time. |
| `product kids` | 528 | The nodes that make the value of a node, but an `@`, whose operands are read by `operands contracted`. |
| `operand letters` | 534 | An operand of `@`: the letters of its read, or the operands of the `@` it is. |
| `shared letters` | 540 | The letters two of the lists have. |
| `call faults` | 544 | The faults of a call to the matrix product or to a group written with its numbers. |
| `lanes faults` | 556 | A row on lanes (ASSUMPTIONS A186) takes and gives groups whose sizes the build knows, 1 to 64 elements on one axis (FR-COMP-034 points 1 and 10): a group is held as its lanes, one for each element. A pick writes its positions in the source, each in the groups it picks from (point 11); an instruction writes its immediates in the source (point 2). |
| `lanes operand fault` | 561 | — |
| `group sized` | 572 | A group of one axis whose size the build knows, 1 to 64 elements. |
| `group size` | 577 | — |
| `positions fault` | 584 | The positions of a pick: numbers written in the source, each below the lanes of the groups it picks from, those of the second after those of the first. |
| `lanes known` | 591 | The lanes of the groups a pick picks from, when the size of each is known (else `group sized` says it). |
| `lanes added` | 594 | — |
| `position fault` | 598 | — |
| `whole fault` | 611 | An arithmetic or bit operation between two whole tensors, neither read by subscripts, does not build (FR-COMP-030 point 5); `==` and `!=` compare them whole. An operation between a whole tensor and a number does not build, comparisons too (TS-COMP-030). |
| `number with whole` | 620 | One operand a whole tensor and the other a value of a named type that is no tensor. |
| `named value` | 623 | Whether a type is a named type (a type still unknown or in error says nothing). |
| `whole operand` | 636 | An operand that is a tensor as a whole: of a tensor type, with no node that goes over the elements of a tensor at any depth (`a_i * a_i` in `a_i * a_i + b_i` is element-wise before it is wrapped as one). |
| `over ids of` | 642 | The nodes of a tree under which, or at which, a node goes over the elements of a tensor (`goes over`), by their ids: one walk from the leaves up, so a chain `a_i + b_i + c_i + ...` costs its length, and every operator reads its operand in constant time (FR-COMP-047 point 11). |
| `over ids below` | 646 | Whether e goes over elements at it or below it, and the ids found so far with those of e's tree. |
| `over ids with kid` | 651 | — |
| `over ids noted` | 656 | — |
| `product fault` | 661 | `@` between two tensors that are not read by subscripts is the matrix product: rank 2 each. |
| `is subscripted` | 667 | Whether an expression is a read of elements by subscripts. |
| `written rank` | 672 | The rank a tensor type writes, when it writes one. |
| `rank said` | 676 | The rank of one side of a matrix product as its message writes it. |
| `group fault` | 680 | The faults of a group written with its numbers: 1 to 64 of them, all written in the source. |
| `is literal` | 686 | Whether an expression is a literal. |
| `subscript names` | 693 | The walk keeps the locals in scope by their spelling: a pattern binds its locals for what follows it, a lambda and an arm for their bodies, the lines of a `//` for one another and the result. |
| `binding subscripts` | 697 | The names a `=` binds that the lexer reads as subscripts, said where they are bound. |
| `after letters` | 704 | The value as it is written: one given the letters of a name stands where those letters do, and under it is the value. |
| `scoped kids` | 712 | The nodes under a node, each with the locals in scope there by their spelling: a pattern binds its locals for what follows it, a lambda and an arm for their bodies, the lines of a `\|\|` for one another and the result. |
| `scoped arm` | 724 | The condition and the result of an arm, each with the scope its patterns bind. |
| `scope of` | 729 | The scope with the spellings of some locals added, each with its type. |
| `scope named` | 735 | The locals bound to a value. A name with letters whose value reads elements makes the tensor of the word before its `_`: `b_ji = a_ij` makes `b` (FR-COMP-031 point 16), so that word names it too. One whose value reads none is a whole name: `round_keys = Tensor[...]` makes no tensor `round`. |
| `made with letters` | 741 | — |
| `stem named` | 747 | The tensor a name with letters makes, under the word before its `_`. |
| `pats locals` | 754 | The locals the patterns of a list bind, in the order of the walk. |
| `bound subscripts` | 758 | A local bound by a name the lexer reads as a subscript (`h_x`), where `h` is a tensor in scope. |
| `bound subscript` | 761 | The fault when a name bound reads as the subscript of a tensor in scope. |
| `names tensor` | 769 | Whether a word names a tensor in the scope. |
| `local place` | 775 | Where a local is bound; the whole body for one of no place. |

## `lib/front/check/texts.ridgun` (144 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `Shown` | 27 | What the rule reads: the rows, the declared types whose parts have no text, and the text of a type for what is said. |
| `text faults` | 29 | The faults of values shown that have no text, and of `idem ::` parameters not compared by value, over every function. |
| `idem compared` | 36 | An `idem ::` function keeps a result for each different arguments: a parameter that is not compared by value stops the build, at the declaration. |
| `shown fault` | 47 | A value given to the row that makes the text of a value, of a type with no text; or one that holds a tensor written `Tensor`, whose elements are of a type not written: its text depends on that type, which the tensor does not carry when the program runs (FR-COMP-020 point 7). `ks`: the variables of the signature a letter names. |
| `holds unwritten` | 82 | Whether a type holds a tensor whose element type is a variable that the signature does not name by a letter. |
| `lettered vars` | 95 | The variables of the signature of a function that a letter names. |
| `var of letter` | 100 | The number of the variable a letter of a signature names. |
| `makes text` | 103 | Whether a symbol is a row of the registry that makes the text of a value. |
| `has no text` | 109 | Whether a type is a function, a type of another thread with no text (an agent, a sink, the place of a reply), or holds one in its arguments or parts. |
| `textless leaf` | 112 | What a leaf of a type says of having no text: a function has none. |
| `type spelling` | 118 | The name a built-in type is spelled by in the registry; a type of a source has none. |
| `textless types` | 126 | The types with no text: those of threads, and the declared types a part of which has none, at any depth. |

## `lib/front/check/typed.ridgun` (1005 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `TFn` | 27 | A function of T: its symbol, its parameters, its body, how many locals it has, the type of each local and the place each local is bound at. |
| type `TExpr` | 29 | An expression of T: its place, its number, its type and its form. |
| type `TKind` | 43 | The kinds of N, typed; `TECall` and `TERef` name the chosen symbol and the types of its variables; `TEInject`, `TESpread`, `TEPack`, `TEDrop`: the conversions (03 §6); `TEPack k f`, a function of several parameters given where a function of its first k and one tuple of the rest is wanted (the step of an agent, FR-COMP-009 point 1). `TEEach`: an element-wise expression (06, loops; FR-COMP-031), the letters of the axes it goes over and its body, the operations on one element, with reads with letters and numbers at its leaves. `TEError`: a node stage 5 could not type, with the operands it was written with, typed (law 5: a fault under it is said at its own place). |
| type `TArm` | 45 | An arm of a choice: its patterns, its condition if any, its result. |
| type `TBind` | 47 | A line of a `||` block or a binding: its pattern and its value. |
| type `TField` | 49 | A field of a record given a value. |
| type `TAxis` | 51 | — |
| type `TRange` | 53 | A range: where it starts and where it ends. |
| type `TPat` | 55 | A pattern of T: its place, its type and its form. |
| type `TPKind` | 60 | `TPAmong`: a member of a union written with a pattern that takes every value of the member's type, as the constructors those values may have, each with the number of its parts, and that pattern. Stage 6 and the lowering write it when they read a match by heads (`plain pat`); T never holds it. |
| `RowsAsked` | 65 | What the typed core asks of the table of rows: the scalar operation a symbol is carried out by, and the rows of each operator, each with the type of its operands and its result. |  |
| `t written` | 70 | The function of T with what solving said and what the verifier finds: each node of N with its type, the symbol chosen with its instantiation, and around it the conversions the answer has for it. |
| `uses broken` | 79 | A function that uses a declaration whose signature holds the type of an error rests on what was said where that signature is written. |
| `chosen broken` | 82 | Whether the symbol chosen for a place has a result or a parameter whose type holds an error. |
| `signature said` | 86 | A function whose signature holds the type of an error rests on what was said where it is written. |
| `written node` | 90 | The typed node of a node of N: its type resolved, its kind written from the answer, and the conversions the answer has for its place around it. |
| `each wrapped` | 106 | A node is an element-wise expression when it is an operation of the table of scalar operations (`sc` names the row of a symbol) whose value is a tensor, the width of one (`as U8`), a read of a tensor at the place one gives (`t_(x_i)`), or a write of a tensor at its letters (`a_i = e`, point 16) or at the place one gives (`q_(p_i) = v`, point 14), and an operand of it goes over elements: a read with a letter for each axis it reads (`a_ij`), or an element-wise expression; every other operand is one number for all the elements. It is written `TEEach` from the leaves up: those under it are opened into its body, and its letters are those of its read with the most letters, of which every other read has some, in any order (point 2; FR-COMP-010 point 2, one rule of indices). Any other combination is not one: the operation takes its operands as whole tensors. |
| `each body` | 111 | — |
| `one or each` | 154 | An operand of an element-wise expression goes over the elements, or is one number for all of them. |
| `each opened` | 158 | An element-wise expression as its letters and its body. |
| `is scalar row` | 192 | — |
| `eached` | 200 | The node `e` as an element-wise expression of the body, when the letters of its reads fit; else `e` as it was, its operands whole. The letters are asked of `e` and not of the body: an operand that is an expression itself has the letters of all its reads, so none is gone over again at each operation around it. The letters are asked of `e` and not of the body: an operand that is an expression itself has the letters of all its reads, so none is gone over again at each operation around it. The letters are asked of `e` and not of the body: an operand that is an expression itself has the letters of all its reads, so none is gone over again at each operation around it. |
| `longer letters` | 207 | — |
| `letters fit` | 215 | The letters of a read are letters of the space, in any order: one rule of indices for the element-wise expression, the product and the transpose (FR-COMP-010 point 2), a read at axes of the space in the order its letters give. |
| `kept read letters` | 220 | The letters of the axes a read keeps, each with one and each once, in their order; an axis at a value gives none, and a read that keeps an axis with no letter, or none, has no letters. |
| `value axes letters` | 232 | The letters of the axes of a value, in their order: of an element-wise expression, its letters; of a read, those of the axes it keeps. |
| `goes over` | 268 | Whether a node goes over elements: an element-wise expression, or a read whose kept axes each have a letter (`kept read letters`: `a_ij`, `a_(i, 3)`, `a_(i=0..2, j)`; FR-COMP-010 point 2). |
| `goes diagonal` | 304 | Whether a letter stands at two axes of a read or a write: what is read or written is then a diagonal of the tensor and never the tensor as it lies, so it is a loop also where it stands alone (FR-COMP-031 point 17). | 1.1.68.165 |
| `axis run` | 310 | The letter an axis runs with. | 1.1.68.165 |
| `letters written` | 318 | The letters a tensor is written at element by element: every axis has one, or some stand at two axes, whatever the others are taken at. Any other write is of a part of the tensor as it lies. | 1.1.68.165 |
| `lettered axes` | 324 | The letters of the axes of a read, each once, when every axis runs with a letter. |
| `opened each` | 334 | An element-wise expression as the body it holds; any other node as it is. |
| `leaf letters` | 342 | The letters of every read with letters in a body: those under an operation, a width, the place of a read or a write by index, the value written; a read with letters is a leaf, and a write at its letters has them. |
| `leaf here` | 347 | The letters a node has itself: a read at the letters of the axes it keeps, a loop over its letters, a write at its letters. |
| `letters of access` | 353 | The letters a read keeps or a write is made at, when each of its axes has one. |
| `leaf below` | 361 | The nodes under a node where letters are looked for: the operands of an operation, a width, the places of a read or a write by index, the value written; a read at its letters is a leaf. |
| `axis indices` | 374 | The values that place a read or a write by index, an axis at a time. |
| `index placed` | 378 | The index of a place by index, at a letter or a name; a letter kept has none. |
| `row chosen` | 385 | The symbol chosen, or its row for the types it was chosen with, the operands and the result, when it is an operator with one for them (03, M; `typed rows`). |  |
| `whole function` | 393 | A function type with every operand it takes: one that gives a function of the rest takes those too. |  |
| `written kind` | 399 | The typed kind of a node of N, naming the symbol and instantiation chosen for calls and references and writing its parts recursively; a node with no choice is an error that keeps its parts. |
| `let written` | 454 | A value bound to a pattern. Of a statement the types decide (`NByType`), one that turned out to write the elements of a tensor names nothing: it is done before the rest, as any write. | 1.1.68.164 |
| `done in` | 458 | — | 1.1.68.176 |
| `kept node` | 464 | The node the types kept: the meaning chosen, or the node itself when it has one. | 1.1.68.164 |
| `resolved inst` | 472 | An instantiation with its type or size resolved by the answer. |
| `converted` | 477 | A node with the conversions the answer has for its place around it. |
| `packed fn` | 488 | The type of a function of several parameters taken as one of its first k and a tuple of the rest. |
| `message params` | 498 | — |
| `result twice` | 503 | — |
| `twice word` | 507 | — |
| `injected` | 511 | A node made a value of a union through one step of the path of injection. |
| `field chosen` | 516 | The field chosen for a place: in solving it records the field with its type from the record's arguments, and in T it reads that choice back, or the name written when none was made. |
| `written axis` | 522 | The typed form of one axis of a tensor read or write. |
| `written arms` | 529 | The arms of a match, their patterns side by side in the numbering of the node. |
| `written ways` | 537 | The ways to take one arm, and the patterns of the node after them. | 1.1.68.169 |
| `maybe written` | 543 | The typed form of an optional node, when there is one. |
| `written binds` | 547 | The typed lines of a parallel block, each pattern paired with its value. |
| `written pat` | 554 | A pattern numbered k of node n, its parts numbered after it. A pattern of a value of a member where the union is matched (ADR-0039 rule 5) is, as a value of it is, inside the constructors of the members the answer went through, the outer last. |
| `pat injected` | 567 | — |
| `literal typed` | 572 | A literal as its type says: a text in single quotes is a character where it is of a type that is no `String` (`one character`), and a text everywhere else. | 1.1.68.168 |
| `literal place` | 580 | Where the equations of a pattern put the type of its literal (`pattern equations`): apart from that of the value matched, which may be a union the literal is a member of. | 1.1.68.168 |
| `written pat kind` | 584 | The typed kind of a pattern, with the constructor chosen by the answer and its parts already written. |
| `t kids` | 604 | The direct sub-expressions of a typed node, in order; those of an error too, so every walk of T reaches them. |
| `local type of` | 641 | The type of the local numbered `l`: an error where the check of its value ended in one, which is said there. `t written` gives every local of the function a type; one with none is said by the verifier (`untyped local`), so it reads as an error too. `t written` gives every local of the function a type; one with none is said by the verifier (`untyped local`), so it reads as an error too. | 1.1.68.176 |
| `type held` | 649 | The type a value holds: of a local, the type of the local, which every read of it has; else the type on the node. A read given to a row may carry less of its type than the local: a tensor of a rank, given where a tensor of any rank is asked, keeps its rank in the local. |
| `t sites` | 656 | What `pick` gives for every node of a tree, the node before its parts, the parts in order. |
| `flat arms` | 659 | The conditions and results of a list of arms as a flat list of expressions, in order. |
| `flat axes` | 664 | The expressions of a list of axes as a flat list: the index, or the bounds of a range. |
| `t pats` | 672 | The patterns a node binds, in order. |
| `p sites` | 708 | What `pick` gives for every pattern of a list and the patterns inside each, the pattern before its parts, the parts in order. |
| `p kids` | 711 | The direct sub-patterns of a typed pattern. |
| `printed t` | 730 | One function on one line: its symbol, its parameters with their types, and its body, each node as N prints it with `: type` after it. One pass, as the printer of N: the pieces are gathered, the last first, and joined once, so the cost is the size of the tree at any depth (a chain of lets nests as deep as it is long; a text built inside the text of each node cost the square of the depth). |
| `local text` | 735 | The printed form of a local: its number and its type. |
| `tn` | 739 | A node gathered: `(`, its form and parts, `)^`, its number and its type. |
| `tns` | 743 | Nodes gathered side by side, a space between two. |
| `tk` | 748 | The form of a typed node and its parts, gathered. |
| `tafter` | 783 | The nodes of a read after a space, when it has some. |
| `tword` | 787 | A word after a space, when it is one (the algebra of a read). |
| `tarms` | 792 | The arms of a match gathered, a space between two. |
| `tarm` | 797 | An arm gathered: its patterns, its condition if any, and its result. |
| `way texts` | 802 | The ways to take an arm, `or` between two. | 1.1.68.169 |
| `tbinds` | 805 | The lines of a `||` gathered, a space between two. |
| `tbound` | 810 | One line of a `||` gathered: its pattern and its value in parentheses. |
| `tfields` | 813 | The fields of a record or an update gathered, a space between two. |
| `tfield` | 818 | One field gathered: its name and its value in parentheses. |
| `letters text` | 821 | — |
| `algebra text` | 826 | Where a read stands, in the text of T: nothing out of the algebra, `under` and the letters of the result under it. |
| `inst text` | 831 | The printed instantiation of a symbol in square brackets, empty when there is none. |
| `one inst text` | 835 | The printed form of one instantiation: a type, or a size. |
| `pats text` | 839 | The printed forms of a list of patterns, joined by spaces. |
| `pat text` | 842 | The printed form of a typed pattern with its type. |
| `pat kind text` | 845 | The printed form of the kind of a pattern. |
| `literal text` | 859 | The printed form of a literal. |
| `pat binds` | 867 | The locals a pattern binds, by their numbers. |
| `pat bound` | 871 | The local a pattern binds itself. |
| `arm span` | 878 | The place of an arm: its first pattern, else its condition, else its result. |
| `ArmWay` | 885 | A way to take an arm of a match, by the order they are tried in: the number of the arm, the arm, and the patterns it has there, one for each value matched. | 1.1.68.169 |
| `arm ways` | 887 | — | 1.1.68.169 |
| `way span` | 891 | The place of a way: its first pattern, else the place of the arm. | 1.1.68.169 |
| `arm locals` | 896 | The locals an arm binds: those of its first way, which are those of each other, in one order. | 1.1.68.169 |
| `read in error` | 906 | No unknown in any type of a node or a pattern; the type of what could not be read only in a function that said a diagnostic, from where it spread by its uses (05, step 5): said here, or by stage 4 where it left a node or a pattern of an error. |
| `error places` | 909 | The places in a node where an error stands: the node itself when it is an error, one that writes a type in error (`3 as Foo`, `Tensor[Foo * 3]`, said by stage 4 at the type; FINDINGS E583), or its patterns that hold one. |
| `form in error` | 918 | A tensor made with a type written in error. |
| `axis alone` | 924 | An axis kept at a letter alone, with no range: an index only under the algebra of indices. A read out of the algebra with one is of the type of an error, and stage 6 says its one fault at the letter (FR-COMP-010 point 2), so `error places` holds it: without it the verifier of T found the type of an error in a function where nothing was said yet (FINDINGS E478). |
| `has error pat` | 930 | Whether a pattern is an error or has a part that is. |
| `verify t` | 935 | The faults the verifier finds in a typed function, given the places where a diagnostic was said. |
| `untyped local` | 939 | A local read or set that the function gives no type. | 1.1.68.173 |
| `read faults` | 946 | A function called, or given as a value, that stage 4 did not read has no body to build. | 1.1.68.168 |
| `node faults` | 953 | The faults of the type of a node and of what the variables of its symbol took. |
| `inst types` | 957 | The types the variables of the symbol a node names took; a size is read by `size faults`. |
| `inst type` | 960 | The type an instantiation holds, none for a size. |
| `size faults` | 965 | No unknown size in what the variables took. |
| `size fault` | 968 | The internal fault when an instantiation holds an unknown size. |
| `insts of` | 974 | The instantiations of the symbol a node names, none for any other node. |
| `inst of` | 1009 | The types the variables of the symbol a node names took. |
| `pat faults` | 1044 | The faults of the type of a pattern and of what the variables of its constructor took. |
| `pat inst` | 1047 | The types the variables of the constructor a pattern names took, none for any other pattern. |
| `type faults` | 1061 | The internal fault when a type holds an unknown, or holds an error in a function that said nothing. |
| `has meta` | 1067 | Whether a type holds an unknown at any depth. |
| `shape meta` | 1078 | The shape written in T: an unknown nothing told is of a rank not known. |
| `any dim meta` | 1084 | Whether any dimension of a list is unknown. |
| `any type` | 1091 | Whether any type of a list satisfies a test. |

## `lib/front/check/unify.ridgun` (833 lines)

| Function or type | Line | What it does |
|---|---|---|
| type `MetaMap` | 27 | A table by the place of an unknown: by node, then by the number of the unknown in its node; and by local. |
| `no metas` | 29 | An empty table by the place of an unknown. |
| `meta find` | 32 | The value a table holds for the place of an unknown, if any. |
| `meta put` | 44 | A table with the value of the place of an unknown set. |
| `meta pairs` | 51 | Every place of a table with its value, by node, then by local, then by variable written alone. |
| `node pairs` | 54 | Every place of one node with its value, as pairs. |
| `at pair` | 57 | The place of unknown k of node n paired with its value. |
| `within pairs` | 60 | Every place of the nested places of one node with its value. |
| `within k pairs` | 63 | Every nested place of one unknown of a node with its value. |
| `within pair` | 66 | The nested place of node n, unknown k and part j paired with its value. |
| `alone pair` | 69 | The place of a variable written alone paired with its value. |
| `local pair` | 72 | The place of a local paired with its value. |
| `is meta` | 76 | Whether a type, as bound so far, is still an unknown. |
| type `Why` | 88 | Why two types must be one: which rule of 05 stated it, for the words of a diagnostic. |
| type `Candidate` | 95 | A declaration a call may be, its signature made unknowns of the place that asks: the symbol, the types of its parameters, the type of a last parameter that takes all that follows, its result, what its variables became, and the set of the unknowns the registry gives one (`Sig`). The type of each operand the rest takes is in `cand_rests` when its variable is used nowhere else (each operand of `echo` has a type of its own), else the rest's type for each. |
| `ref type` | 98 | The type of a candidate as a value: a function of its parameters, or its result when it has none. |  |
| type `Inst` | 105 | What a variable of a signature stands for at a place: a type, or a size (a variable written only among the dimensions of a tensor). |
| type `Fit` | 112 | How the operands of a call are related to the parameters of the candidate chosen, and its result to the node's: already wanted as them (one candidate: what each operand is handed down states it); a value of each where the parameter is wanted (several candidates); a pattern, whose parts are of the types of the fields and whose constructor is one of the type matched or of a member of it (ADR-0039 rule 5: a constructor of a member is a constructor of the union). |
| type `Place` | 116 | Which place wants a value: the result of a function, or an operand. `Result` is a type of the language, so its constructor here is `AtResult`. |
| `Offer` | 122 | What a callee offers at a place, not read yet: the callee as N names it, the numbers its unknowns are made of (node, and place in the node), and what asks. The signatures are the callee's, one for the program: an operator has a row for each pair of types it takes, some thirty, and a function of n operations that held them written for each place from the start would hold them n times, to keep one of each. | 1.1.68.175 |
| `Asking` | 126 | What asks a callee: a call; an operation on elements read at letters, whose shape is told apart; a pattern; a name given as a value. | 1.1.68.175 |
| `Applied` | 157 | What must hold between types (11 §2). `Eq`: two types are one, at node n. `In`: a type is one of a set. `Choose`: node n is a call of one of the candidates, with the nodes of its arguments, their types and its result; `ChooseRef` the same for a name given as a value, its type a function. `ChooseOf`: a choice nobody has read yet, by the callee and its place (`Offer`), before the arguments and the result (`offer opened` writes its candidates when it is first met). `HasField`: node n reads one of the fields of a record, of the record's type, giving the field's type; or writes it, with the value at the node given: a value where the type of the field is wanted. `Member`: a value of the type had, at node n, stands where the type wanted is asked (ADR-0039). `Widen`: node n gives a value of the type given at the width given, the result (FR-COMP-031 point 13). `Apply`: node n applies a function value, what gave it and its type given, to the arguments at the places given, of the types given, giving the result (FR-COMP-014: fewer arguments give a function of the rest, more apply the result to the rest). `MakeAgent`: node n makes an agent from the operands, the step first, with the unknown of what it answers, giving the agent (FR-COMP-009 point 1). `Answers`: the agent of node n, whose step (the node after it) gives the type given and keeps the state given, answers the unknown given. `Read`: node n reads a tensor of the type symbol and element given along its axes, giving the value (FR-COMP-010, FR-COMP-031 point 4). `OnTensor`: node n is one of two by whether one of some types, which it waits on, is a tensor (`Fork`). `Regroup`: node n sees the group given at the lane type given, keeping its bytes (FR-COMP-034 point 11), giving the group of that lane. `OnLetters`: node n is an operation on elements whose operands are read at letters (FR-COMP-031 point 2): each with its letters, in the order of its axes, and its type; with True, when the row chosen at n is one of the table of scalar operations. The size of each letter is the one every operand of a size at it writes, and the result has those sizes in the order of its letters. `Meet`: node n has one type made of several values (the arms of a choice, the elements of a list or a tensor), each at its own node: the meet of their types, once each is known (A187). What gave the function an application applies: a call of these names with so many arguments, or any other value. The text of a fault reads it, and no type. | 1.1.68.165 |
| type `Constraint` | 159 | What must hold between types (11 §2). `Eq`: two types are one, at node n. `In`: a type is one of a set. `Choose`: node n is a call of one of the candidates, with the nodes of its arguments, their types and its result; `ChooseRef` the same for a name given as a value, its type a function. `HasField`: node n reads one of the fields of a record, of the record's type, giving the field's type. `Member`: a value of the type had, at node n, stands where the type wanted is asked (ADR-0039). `Widen`: node n gives a value of the type given at the width given, the result (FR-COMP-031 point 13). `Apply`: node n applies a function value, of the type given, to the arguments at the places given, of the types given, giving the result (FR-COMP-014: fewer arguments give a function of the rest, more apply the result to the rest). `MakeAgent`: node n makes an agent from the operands, the step first, with the unknown of what it answers, giving the agent (FR-COMP-009 point 1). `Answers`: the agent of node n, whose step gives the type given and keeps the state given, answers the unknown given. `Read`: node n reads a tensor of the type symbol and element given along its axes, giving the value (FR-COMP-010, FR-COMP-031 point 4). `Maps`: node n is a call of a map of the registry (`MapForm`), which waits on its collection. `Meet`: node n has one type made of several values (the arms of a choice, the elements of a list or a tensor), each at its own node: the meet of their types, once each is known (A187). |
| `Posed` | 164 | A constraint as it was posed: its number, which no other has, and what it asks. It is known by its number: woken by n unknowns, or waiting on them, it is met by that number each time and never read whole. Two that ask the same were posed twice, and the second finds nothing left to do. | 1.1.68.165 |
| type `Fork` | 172 | What a node that waits on whether a type is a tensor is in each case, one rule with this as its data (FR-COMP-010 points 2 and 3, FR-COMP-031 point 16; ASSUMPTIONS A158): a call of a map of the registry, on its collection (of a tensor, along its axes; else the map of a list); the value of a left side with letters, on that value (of a tensor, its axes in the order of the letters of the result; else the value as it is); a name such a left side bound, on the type of its local (the type of the node, its meaning as a tensor, and as no tensor). |
| `Site` | 176 | A place written in the source: where it stands, and the type there, which is its own unknown or, for a variable read, the one of its local (`node type`). |
| type `Meant` | 180 | One meaning of a name, held until the type of its local is known: what each of its nodes must hold, the places of its nodes, and what reading it said (ASSUMPTIONS A158). |
| type `Letters` | 184 | The value of a left side with letters: the letters of the result, those of the axes of the value in their order (none when it is read at no letters), the type of the value and that of the node. |
| `LetterReads` | 189 | The reads at letters a value is made of. `LettersAt`: one read, with its letters and the type of its tensor. `LettersOf`: those an operation on elements takes, by its node: a tree, since a node that held every read under it would hold n of them in an operation nested n deep. | 1.1.68.176 |
| `LetterSizes` | 193 | What the reads of a value tell of its letters: the letters of the one with the most, in their order; each letter that any of them has; each size met at a letter, once, in the order the reads are written. | 1.1.68.176 |
| `letters once` | 197 | The letters of a read or a write, in the order they first stand: one that stands at two axes is one letter, which goes along the two together (FR-COMP-031 point 17). | 1.1.68.165 |
| `letter place` | 202 | The place of letter r among the letters ls, counted from k; past their end when it is not one (stages 5 and 7 read the axes of the algebra of indices by it). |
| `letter from` | 205 | — | 1.1.68.176 |
| `MapMakes` | 213 | What a map makes, as its call says it (`MapResult`): the last value so far, from a first of this type; a new tensor; the tensor it goes along, written where it lies. | 1.1.68.176 |
| type `MapForm` | 222 | A call of a map (FR-COMP-010 point 3): its symbol; the candidates of its row, the places, the types of its operands and its result, for a collection that is a list (the map of a list); what it makes of the results of its function (`MapMakes`); the place of its collection; its function, by its number among the operands and the type it is given with; which axes kept of the collection are gone along (`Some`, when it is a subscript: a letter, `*` or a range; no axis, when it has none), the whole tensor the collection is read from, and the unknown of what the function gives. |
| type `Maker` | 225 | An agent form: the kind of agent, the symbol of the form and the type symbol of what it makes. |
| type `Access` | 230 | A tensor read, or written: a write of several elements takes their tensor, or one number for all of them (FR-COMP-031 point 14). |
| type `Index` | 236 | An axis of a tensor read or written: taken at an index, of a type still to be known (a number, or a tensor of numbers that gathers), or kept with its size. Which kept axes a map goes along is the map's (`Maps`); a read gives the tensor of every axis kept. |
| type `Conversion` | 246 | What a node became beside its type: the value of a member made a value of its union, a value dropped where `()` is wanted, a tuple given where its parts are the parameters, a function of several parameters given where one of its first k and a tuple of the rest is wanted (`Packs k`, the step of an agent whose message is several parameters, FR-COMP-009 point 1). A member of a member is made a value of the outer union through each, the inner first, each member with the union it makes. |
| type `Solve` | 260 | The solution: the unknowns bound; the dimensions bound; the shapes bound; the set of types each unbound unknown may still be; the constraints waiting on each unknown, a set by their places; those woken by a binding, to be run again; those set aside for the end of the function (`release`); the values given where a type writes the shape of a tensor; the unknowns two types are one through, whose shape no later value changes alone (`is marked`); what was read of the shape of a type (`shape read`); what the reads under an operation on elements tell of its letters, by its node, once each has its type (`reads sized`); the types of agents; what is said where two built-in types meet; the candidate chosen for each place; the conversion of each place; the meaning written of each place that waited on whether a type is a tensor (True: of a tensor); each place written, with its span and its type (`Site`); what was said; how many unknowns are bound and how many choices, meanings and conversions were written: the measure of every loop of 11; how many constraints were posed, which numbers the next (`posed`). The unknowns bound to unknowns are a union-find (05, step 4): each root keeps the size of its set, and a smaller set joins a larger, so a chain from any unknown to its root has at most log n links. |
| `MetNote` | 263 | What the registry says where a type of the symbol given meets one of the symbol asked (`type notes`). | 1.1.68.172 |
| `Woken` | 269 | The constraints woken and not yet run, under the node each stands at, the newest first. The least node is taken first, and the nodes are numbered as the program is written, a value before what reads it: so a name has the type of its value before a use asks another of it, and a conflict is said at the use, whichever of the two woke first. The types found are the same in any order. | 1.1.68.176 |
| `Wake` | 274 | What a step woke: a constraint, or all that waited on an unknown. What waits is as much as the function has, and most steps are tries of a candidate, whose solution is left: a step only notes what it woke, and each constraint is put under its node when one is taken (`woken by node`), from the solution kept. | 1.1.68.176 |
| `none woken` | 276 | Nothing woken. | 1.1.68.176 |
| `posed` | 280 | Constraints posed, each with the next number. | 1.1.68.165 |
| `asked now` | 284 | Constraints posed and woken: each is run when its node is the least that has any. | 1.1.68.165 |
| `woken put` | 289 | The constraints woken and not yet run, under the node each stands at, the newest first. The least node is taken first, and the nodes are numbered as the program is written, a value before what reads it: so a name has the type of its value before a use asks another of it, and a conflict is said at the use, whichever of the two woke first. The types found are the same in any order. |
| `woken by node` | 292 | What was woken, each constraint under its node. | 1.1.68.176 |
| `wake constraints` | 295 | The constraints of one thing woken. | 1.1.68.176 |
| `place node` | 301 | The node a place stands at; the type of a local and a variable written alone stand before every one. | 1.1.68.172 |
| type `ShapeRead` | 308 | A type whose shape a constraint read, what it was then, and the type that was made of it. |
| `fresh solve` | 310 | — |
| `progress` | 315 | How much is settled: the unknowns bound, the choices made and the constraints set aside or said. It grows with each step that does work, so a loop on it ends. |
| `find` | 319 | The type an unknown is bound to, followed to its end; a type that is not an unknown, as it is. |
| `shape found` | 332 | The shape an unknown shape is bound to, followed to its end. |
| `resolved` | 341 | A type with every bound unknown in it replaced by its type, all the way down. |
| `resolved dim` | 349 | A dimension with its bound unknowns replaced by what they are bound to, all the way down. |
| `occurs` | 359 | Whether an unknown stands inside a type (the occurs check): binding it there would make a type that contains itself. |
| `joined` | 373 | Two types made one, or nothing when they cannot be: the six cases of 05, after `find` on both. Nothing is said here; `unify` says it. |
| `then shapes` | 332 | An operator: two shapes made one in a solution, when there is one. |
| `joined shapes` | 396 | Two shapes made one: a shape not found yet is the other; two of known rank have as many axes, each of one size; with a rank not known nothing more is known of either, and the place that writes one asks it (`hold`). |
| `shape bound` | 407 | A shape not found yet bound; what waited on it is woken. |
| `end meta` | 412 | The last unknown a type is bound through: the one whose binding is the type `find` ends at. |
| `joined all` | 419 | Joins two lists of types pairwise, or nothing when they differ in length or a pair cannot be joined. |
| `joined written` | 429 | Two applications of one type join on the arguments both write: a built-in type written with its last parameters left out (`Agent In Out`, `types left out`) says nothing of them (FR-COMP-009 point 5), as a tensor type that writes no sizes says nothing of its shape. |
| `joined dims` | 437 | Dimensions unify like types: two sizes are one when equal, two variables when the same, an unknown size is bound to the other. A tensor type that writes no sizes says nothing of its shape (`Tensor[U8]`, the tensors of the registry): its dimensions join any. |
| `joined dim` | 443 | — |
| `dim pair joined` | 448 | Two dimensions resolved: an unknown is bound to the other (one unknown to itself is no binding); a dimension of a tensor that writes no sizes joins any; a size or a variable joins only its equal. |
| `fixed dim joined` | 465 | A size or a variable d joined with e. |
| `dim bound` | 474 | A solution with an unknown dimension bound to a dimension. |
| `bind` | 481 | An unknown bound to a type: not inside it; one of its set when it has one (an unknown bound to another unknown gives it the common part of the two sets); the constraints that waited on it woken. |
| `roots joined` | 494 | Two roots joined: the root of the smaller set points to the larger, which keeps the common part of their sets of types and the sum of their sizes; what waited on the one bound is woken. |
| `root kept` | 501 | Binds the root of the smaller set to the larger, which keeps the common part of their sets and the sum of their sizes. |
| `size of` | 509 | The size of the set an unknown roots, 1 when it has none recorded. |
| `common sets or none` | 515 | The common part of two sets, when either unknown has one. |
| `bound to` | 520 | — |
| `mark carried` | 526 | An unknown bound to another: the one that stays is marked when either is. |
| `common sets` | 532 | The common part of two sets of types; with no set on the other unknown, the first set. |
| `same head` | 538 | Whether a type of a set and a type had have the same head: the same type symbol, the same constructor of a type; a set holds the types a literal or an operand may be. |
| type `TypeHead` | 546 | What the head of a type is, as one value: two types have the same head when these are equal; an unknown and the type of an error have none. |
| `type head` | 548 | — |
| `in set` | 561 | The set of types an unknown may still be: joined with the sets it has by their common part; a type that is no unknown is one of the set or is said. |
| `one of set` | 574 | Whether a type that is no unknown is a type of a set: of its head, and one with it (a tensor of the set's element, of any shape). |
| `equate` | 582 | Two types made one at node n, or a diagnostic there that prints both and why. The unknowns the two types still hold are then of the error type: what rests on them was said here. Two types of which one holds the error type rest on a fault said before, and nothing more is said. |
| `value joined` | 591 | A value of the type had put where the type wanted is: one in all but the shapes each says, which are asked at the end. The type wanted takes a copy of what is known of the value, so what one says later is never believed of the other; what is still unknown of the value is one with what is wanted of it from now on, and is marked. |
| `marked` | 597 | — |
| `is asked` | 602 | Whether a function has asked a shape of the unknown a type is bound through: no value given to it lowers it any more, and each is asked where it is given. |
| `last meta` | 608 | The last unknown a type goes through, bound or not. |
| `is marked` | 615 | Whether the unknown a type is bound through is marked. |
| `equated` | 620 | — |
| type `Meeting` | 639 | What one type says of a shape and another does not: a rank not known, a size known at run, the last parameters of a type left out (FR-COMP-009 point 5). Types only ever come down to what is known of every value they stand for, in whichever order the values come; what a function or an agent takes goes the other way, since it is given to it. The type of a side is changed at the unknown that holds it; a part written with no unknown changes in the type around it, and a type that is written stays as written. `MeetBoth`: two types that are one, each what both say (what they take, what either asks: the unknown is then asked that shape). `MeetTaker`: a value of the first given where the second is wanted. The unknowns that take come down: those of the type wanted, and the parameters not written of a function given. `MeetAsked`: the same place, when all have come down: a function given that is written to take a shape asks it of the unknown of the type wanted that gives to it. Each value given to that unknown is then asked where it is given (`kept shapes`). |
| `values meet` | 641 | What two values made one are both known to be (05, Shapes; A187), before they are made one: what one type says and the other does not is said of neither, in whichever order they meet. A rank not known, a size known at run, the last parameters of a type left out (FR-COMP-009 point 5): the parts of a type meet the same way, and what a function takes the other way round, since it is given to both. The type of a side is changed at the unknown that holds it; a part written with no unknown changes in the type around it. What is left to differ, the join refuses. |
| `values given` | 646 | — |
| `ask given` | 651 | — |
| `type meet` | 658 | `gives`: the two type meet at what both say; without it, at what either says. |
| `all meet` | 680 | — |
| `rest met` | 690 | The last parameters of a type one side leaves out: one of the two lists is empty. |
| `sides put` | 703 | — |
| `side met` | 709 | — |
| `asked mark` | 717 | — |
| `side put` | 721 | — |
| `lowered to` | 729 | An unknown whose type comes down; what reads it is woken. | 1.1.68.176 |
| `meet shapes` | 732 | — |
| `both shapes meet` | 741 | — |
| `both sizes meet` | 752 | — |
| `is agent` | 760 | — |
| `bears shape` | 764 | Whether a type holds a tensor or an agent: what a type may leave something out of. |
| `shape noted` | 776 | Notes a constraint that gives a type, or a part of one, to a place: when every type is known it says once more what it gives. |
| `shapes noted` | 780 | Constraints that are met where they are posed, noted. | 1.1.68.165 |
| `meeting note` | 787 | What is said beside a type given and a type asked that do not meet: the two forms of a lambda, or how what is asked is written. | 1.1.68.172 |
| `type note` | 791 | What the registry says of a value of one built-in type given where one of another is asked. | 1.1.68.176 |
| `form note` | 799 | Two function types of which one takes one value and the other several: the note that tells `(a b => ...)` from `((a b) => ...)` (FR-COMP-013 point 2), naming both forms since the types do not say which side the lambda is. |
| `forms differ` | 804 | One arity 1 and the other more. |
| `rests on fault` | 808 | Whether a type of these holds the error type: what is made of them rests on a fault said before. |
| `holds error` | 811 | Whether a type holds the error type at any depth. |
| `free metas` | 823 | The unknowns a type still holds, after what is bound. |
| `metas in` | 826 | The unknowns that appear in a type at any depth. |
| `meta here` | 830 | The unknown a type is. |
| `errors through` | 842 | The unknowns of a type joined with the error type are of the error type too: the fault was said where the error is, and nothing that rests on it is said again. |
| `error bound` | 846 | An unknown of the error type: a fault about it was said, nothing more is. |
| `constraint place` | 850 | The place a constraint stands for. |
| `constraint kept` | 874 | What waits on an unknown, what is held and what is asked its shape again are each a set, by the place of a constraint and by its number there: a constraint woken by one unknown waits again on the others it reads, so in a list it would stand there twice, and one that reads n unknowns would run 2^n times. | 1.1.68.176 |
| `kept at` | 880 | The constraints a set keeps at a place, by their numbers. | 1.1.68.165 |
| `constraints in` | 885 | The constraints of a set, by the places they stand at. |
| `wait on` | 889 | A constraint waits on an unknown until it is bound; twice is once. |
| `waiters woken` | 895 | What waits on an unknown, woken: none waits on it any more. | 1.1.68.176 |
| `take woken` | 902 | The constraints woken at the least node that has any, each once, in the order they woke, and the solution without them; none when none is woken. One that n unknowns woke reads them all in one run. |
| `said at` | 909 | A diagnostic at the span of a place. A diagnostic at a place, said once: a constraint woken again says nothing new. |
| `place span` | 916 | The span of a place: written for a node and a pattern; a place a node asks for has its node's. |
| `no span` | 924 | The span that stands for a place with no source. |
| `why words` | 927 | The words of a diagnostic for the reason two types must be one. |
| `type text` | 947 | A type as the words of a diagnostic, each symbol by the name of its row. A type as a diagnostic writes it; an unknown that a set holds is written as the types it may be. |
| `texts of types` | 954 | The texts of a list of types as a diagnostic writes them, joined by commas. |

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
| `each body` | typed.ridgun | 106 | — |
| `one or each` | typed.ridgun | 147 | An operand of an element-wise expression goes over the elements, or is one number for all of them. |
| `each opened` | typed.ridgun | 151 | An element-wise expression as its letters and its body. |
| `is scalar row` | typed.ridgun | 186 | — |
| `eached` | typed.ridgun | 192 | The node `e` as an element-wise expression of the body, when the letters of its reads fit; else `e` as it was, its operands whole. The letters are asked of `e` and not of the body: an operand that is an expression itself has the letters of all its reads, so none is gone over again at each operation around it. The letters are asked of `e` and not of the body: an operand that is an expression itself has the letters of all its reads, so none is gone over again at each operation around it. The letters are asked of `e` and not of the body: an operand that is an expression itself has the letters of all its reads, so none is gone over again at each operation around it. |
| `longer letters` | typed.ridgun | 199 | — |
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
