---
id: ADR-0031
title: The words of a body are read as names once, in the scope where they are written, by the templates of the declarations
status: accepted
date: 2026-12-08
supersedes: []
affects:
  - src/main/ridgun/lib/front/read/parser.ridgun (the module pass `resolve scoped state`, the normalization `normalize fns`, `finish op header`)
  - docs/lang/spec.md (natural-language names, operators)
  - FR-COMP-005 (point 5: names of several words)
  - FR-COMP-012 (point 3: names by tiers)
  - FR-COMP-013 (WR-001 to WR-003)
  - docs/compiler/names-inventory.md (the 32 mechanisms this replaces)
  - FINDINGS A61 (RG-128), A62 (RG-129)
  - ADR-0028 (the module word): its rules 4 to 6 are read by the same reading
---
# ADR-0031 — The words of a body are read as names once, in the scope where they are written

## Context
A body is parsed as a row of words. Two passes then decide what the words mean, and they do not agree.
The module pass (`resolve scoped state`) resolves most words one by one. A word that two modules define
becomes `m.word`. The normalization (`normalize fns`) runs later. It joins words into names from one
table of the whole program. A declaration with two or more lower-case words is an operator
(docs/lang/spec.md). Its template, meaning which places are words and which are operands, is used for
the clause heads and then dropped (`finish op header` keeps only the joined name). So a call is matched
by its words wherever they stand. Anything that does not fit is taken as an operand.

Nobody decided this; it follows from the dropped template. Three bugs come from it:
- `add to 3 5` calls `add Int to Int` and gives 8.
- `digits s (i + 1) end` calls `digits end String Int` from another module, with `end` a parameter
  (A61, RG-128).
- A word that two modules define breaks every operator that has it as a word (A62, RG-129).

docs/compiler/names-inventory.md counts 39 mechanisms. 32 of them stand where a general rule should be.
Seven read the whole program instead of the module's scope. The rest are rules for one report,
hand-kept lists, orders that decide, fallbacks and limits.

## Options considered
1. Fix A61 and A62 one by one: check locals in `extract mixfix call`, protect operator words in the
   module pass. This adds two rules to the 32, and the next name that matches a word breaks again.
2. Keep words free in place and read them by scope only. A61 goes, but out-of-place calls like
   `add to 3 5` stay valid. To tell a word from an operand, guesses are still needed.
3. One reading, by scope and by template. Calls follow the template, as an operator's words do in
   every example of spec.md. Programs that write words out of place stop building, with a message.

## Decision
Option 3. These are the rules.

1. **Scope.** A body sees, in this order: its locals; its module's own names; the names of the
   modules its file imports directly; those the modules offer with `export`, followed to their end
   (FR-COMP-032 points 1 and 2; up to 1.1.39 this rule said "the modules they import in turn", which
   FR-COMP-032 had not meant since 1.0.41; the imports are the file's since ADR-0036); the built-ins,
   as one more tier with one table. A name that the module cannot see does not change how a body is
   read, nor does any other declaration in the program.
2. **Templates.** A declaration with several lower-case words has a template: its words and its
   operands, each in its place (`add _ to _`, `digits end _ _`, `respond text _ on _`). A call
   matches a template only with every word in its place. `add to 3 5` matches nothing and is an
   error that names the template. FR-COMP-014 gives the first operand two more places, and only
   those: before the whole call, followed by the template without that operand (`xs map f`;
   `3 add to 5` is `add 3 to 5`), and from a pipe (`3 -> add to 5`). Everything else stays in
   the order of the template. When two templates match at one place, the longer one wins
   (more words). When they are equally long, it is ambiguous and the build stops.
3. **Locals and parentheses.** The longer name comes first, then the shorter (decided by the user on
   2026-12-08). A word that makes a name longer is a word of it, a local too, when the call then fits
   the template of that name: with a parameter `port`, `net local port c` calls `net local port`.
   When the call does not fit, the word is an operand, if the call then fits a declared name: in
   `digits s (i + 1) end`, `digits end _ _` puts `end` second, so `end` is the third operand of
   `digits`. A word in parentheses is never a word of a name: `digits (end) 5 3` gives the
   parameter `end` to `digits`; `(digits end) 5 3` is the name `digits end`. A name of several words
   needs most of its words, so a parameter that matches all of them in their places by chance is rare;
   when it does and the name lacks its operands, the type of the call stops the build. A local may also
   be the first word of a name in scope (docs/lang/spec.md: `err kind eq`). An earlier text of this
   rule, "a local is never a later word", broke valid programs (`net local port c` with a variable
   `port`, the prelude's `prb bits of m 0` with a parameter `bits`) and was corrected the same day.
4. **One reading.** Words become a name once, in the scope of the body, before the name is resolved.
   The whole name then goes to its declaration by the tiers of rule 1. Two declarations of one name
   in one tier are an error in every tier, the own one included.
   **`not` and `with`** are words of a name like any other, read by these rules in the scope of the
   body (decided by the user on 2026-12-09). With `empty` and `not empty` in scope, `not empty xs` and
   `(not empty) xs` call `not empty`; `not (empty xs)` and `not (empty) xs` are the negation. `(not)`
   is the word `not` in parentheses: a word of no name, so `(not) empty xs` is the negation of
   `empty xs`, unless a template in scope takes it as its first operand (`op :: T empty [A]`, whose
   template is `_ empty _`): then the two readings are of one length and the build stops, naming
   the template. `with`, a word and `=` in the middle of a line is the update of a field, whatever
   names are declared. Up to 1.1.27 the tokens of the whole program were changed before the parse
   (`soften name keywords`, names-inventory 1.8): a name of a module not seen changed `not` and
   `with` in a body (FINDINGS A69, A70).
5. **Fields** are names of their own kind in the same scope. A joined name is a function or an
   operator, never a field.
6. **No limits and no order.** The tier of `export` is the full closure. A second definition of
   one name in one module is an error, not dropped. The result does not depend on the order of the
   declarations or of the imports.

ADR-0028 (a module word in front of a name) is read by the same rules: the module word chooses the
scope in which the words after it are matched.

Not in this decision: `e -> v` (whether `v` is bound or called), which depends on the language and
not on names (names-inventory 3.4).

## Consequences
- Requirements to update: docs/lang/spec.md (operators: the words of a call stand where the
  declaration puts them; locals and the first word); FR-COMP-005 point 5; FR-COMP-012 point 3
  (the reading is done in scope, before the resolution); FR-COMP-013 WR-003.
- Tests: cases for each rule in `tests/cases/names/` (positions, locals in later places, a name of
  an unseen module, two modules with an operator word, ambiguity in the own tier, fields); the
  module cases of `tests/runtime/run-modules.sh` keep passing.
- Code: the template is kept with each declaration. One table of templates is built per module
  scope. The normalization matches by template in that table. The module pass resolves joined names,
  not words. The mechanisms of names-inventory sections 1 to 5 go, each one named in the Progress
  section below when it goes.
- Programs: a call with its words out of place stops building, with a message that names the
  template. Each case found in the suite or the gate is written in FINDINGS.

## Order of the work
The compiler builds itself, so each step builds with the compiler installed by the step before.
1. Keep the template with each declaration; match calls by template, the longer name first; a word in parentheses is an operand
   (A61; inventory 2.1-2.4, 2.9, 3.3).
2. Build the table per module scope and read before resolving; the module pass resolves whole names
   (A62; inventory 1.2-1.8, 2.10-2.16, 3.5).
3. The built-ins as one table, the last tier (inventory 4.1-4.3, 2.5): TASK-0118. The encoding of `_` (inventory 1.7, 2.14, 2.15) goes in step 2; TASK-0120 asked for that decision and is closed by this ADR.
4. No order and no limits (inventory 5.1-5.5).

## Size
The reading of names is about 1 500 lines of parser.ridgun (the normalization, 2 990-4 330; the module pass, 4 400-6 240). Each step below is one version, built with the one before and checked by the gate.

## Progress
- 1.1.26 (2026-12-08): rule 1 in the type checker. A call of a local is a call of that local (`resolve callee for args`); a local that is not a function no longer falls through to the function of the same name (RG-127, FINDINGS A63: it built and the call gave `()`).
- 1.1.26 (2026-12-08): step 1. Each declaration keeps its template (`decl template`; `RArityEntry` carries it). A call is matched by the shape of its words and operands (`shape fits name`): the template as declared, or with the first operand before the call or from a pipe (FR-COMP-014); a shape that stops early is a partial application. A word joins the longer name when the call then fits its template, else it is an operand (`longer name or operand`); a word in parentheses is an operand (`__group__`). A call with its words out of place stops the build with a message that names the template (`template error`). Inventory 2.1 and 3.3 are gone; the greedy extraction of 2.2-2.4 stays, checked by the template (RG-128, FINDINGS A61).
- 1.1.26 (2026-12-08): step 2, first part. The module pass reads a call in the scope where it is written (`rewrite call scoped`, `scope join`, `names in scope`): its words are joined with the names the module sees and its locals, and the whole name is resolved to its module (RG-129, FINDINGS A62). Inventory 1.6 and 2.10-2.13 still run for calls that spell no name of several words in scope; they go in the rest of step 2.
- 1.1.26 (2026-12-08): step 2, second part. The head of a call in the module pass is one whole name: the joining of head words (`try consume scoped words`, the special set, inventory 2.10) and the call of the word after a local head (`local head call`, `rewrite local call args`, 3.5) are gone; `scope join` reads names of several words, also partial applications and names given as values. The words of a function given as a value among the arguments are the longest name in scope, with no limit (`scope name run`; 2.11 and its limit of four words, 5.4, are gone). Shapes are compared by runs of words and of operands, so a name already joined (`(digits end) 5 3`) fits; a partial application leaves out only the last operands, never a word. Still to go in step 2: 1.2-1.8, 2.12-2.16.
- 1.1.26 (2026-12-08): step 2, third part. A name that no module this one sees has is read with the same extraction over the functions of the whole program (`unimported join`; 2.12 is gone); the error "is in a module this one does not import" shows the name as written (`'total of all'`, not `'total_of_all'`). 2.13 and 1.6 (the 19 reserved words, the word map) guard the syntax words of the built-ins (`to` of `send _ to _`); they go with step 3, when the built-ins are a tier with templates. 1.2-1.5, 1.7, 1.8, 2.14-2.16 remain.
- 1.1.26 (2026-12-08): the head of a call. (a) `map`, `||map`, `filter`, `||filter` and `fold` are in the table of built-in names (`builtin arity entries`), which is the last tier of every scope: with `map has key` declared, `raws -> map pair of raw` read `map` as the first operand of `pair of raw` (the compiler's `struct classify` stopped type checking). (b) A word of the language at the head (`agent`, `send`, `not`) is never the operand moved before a name (`head reading`): `agent conn step (St 0 0)` read `agent` as the first operand of `conn step`. It still begins a longer name (`not empty`, `to hex`). (c) The first operand moves before a name only when the template has one (`shape fits template`): `agent timed work` read `agent` as the operand of `timed work`, which has none. (d) A reading with the head as that operand that does not fit, whose rest is the name whole in its declared order or the name alone, reads the head as the callee (`head is callee`): `twice the answer` with `twice` a parameter. A rest that stops early stays the template error (`xs add 3 to`; a partial argument is written `xs (add 3 to)`). Why not skip the module join for every reserved word: users name functions `to hex`, `from hex`, `not empty`, `with record`, which are joined there. stable wrote `file X exists` for io's `file exists _` (35 calls); they now follow the declaration. Cases: names/a_language_name_at_the_head_is_never_an_operand, names/a_name_without_operands_takes_none_before_it, names/the_head_of_a_call_in_a_lambda_a_guard_and_a_pipe, names/a_head_before_a_name_written_in_part_does_not_build, names/a_parameter_before_a_name_alone_is_its_callee.
- 1.1.28 source (2026-12-09): step 2, inventory 1.2. The normalization reads each body with the names its module may read, by the one rule of the module pass (`module reads name`: in scope, or no one module has the name alone, or a word of it is in scope); a lifted lambda reads with the function that holds it. A name of a module not seen no longer joins words of a body (FINDINGS A68). The compiler's `fuse/parse.ridgun` used functions of `parser`, which it reached only through `compiler` (FR-COMP-032: what a module imports for its own use is not seen from those that import it), and now imports it. Not chosen: one tree of names per module (most scopes are most of the program: 400 trees for 400 modules), and a set of module keys compared with the file of each name (a second rule that differs from the module pass: the keys of the files of one module, the words in scope).
- 1.1.28 source (2026-12-09): inventory 1.8, the record form. `with`, a word and `=` in the middle of a line is the update of a field wherever it stands in a declared name (`record form in name`); up to 1.1.27 only a name beginning with `with` was checked, and `base with count = 5` did not build when any module declared `base with` (FINDINGS A69). The softening of `not` and `with` still reads the declarations of the whole program: tokens are softened before the parse knows the modules; it goes with the reading in scope.
- 1.1.28 source (2026-12-09): inventory 1.8 is gone. The tokens are no longer changed before the parse. `not` before an operand is the negation, and with nothing after it the word `not` (`loaded or not`); `not (...)` marks its operand as a group. Both readers read `not` and the words after it (`words after not`) in the scope of the module, the longer name first: the module pass with `scope join` (`rewrite not join`), the normalization with the same extraction as any call (`not reading`, `head reading`). `(not) w ...` is the negation unless a name whose template begins with an operand takes it (`lone not reading`): then the build stops. `with` forms are told by their whole shape (`is with block start`), so `with agent step fact f ...` is a call. The record guard of the previous entry went with the softening (FINDINGS A69, A70). Inventory 1.2 is now the module graph of FR-COMP-032 (`sight of`), not the rule of `module reads name`, which copied the leniency of the word map (1.6). Not chosen: two passes over the tokens (the parse twice), and marking every parenthesis as a group (every pattern on an operand would have to look through the mark).
- 1.1.28 source (2026-12-09): inventory 1.7, 2.14 and 2.15 are gone. A `_` written in a name is part of its spelling in every name: a function (as before), a field (`encode scoped types`, the record update, the field write) and a local, at each binder (`encode binder`, `encode pat`: case patterns, lambda parameters, alternatives, `=`, `mut`, `where`, `-> v`). Up to 1.1.27 a field of any type of the program and every local kept the `_`, so they had the spelling of a joined name: a field of a module not seen changed a call (FINDINGS A71), a local `the_size` hid `the size` (A72). A joined name is now never a field or a local by spelling, so the marks that kept fields out of joined names (`field markers of`, `has word prefix`, `lookup word arity`) and the fallback `head as written` are gone. The read of a tensor with one subscript, `a_k` after a local `a`, is decided where the locals are known and spelled `a__S__k` (`one letter read at`); it was told by the spelling `a__U__k`, which a local `hn_k` now has. Not chosen: encoding every identifier in the tokens before the parse (the formatter and the subscripts of tensors read the tokens, and a subscript read needs the locals); the exemption of fields by the scope of the module (fields and functions would still share spellings inside one scope). What a subscript reads (`is tensor base`) is a local or a function of the program with no parameters (`seed_i`); a statement `a_i = e` after such a base keeps its spelling (`bind spelling`), so the type checker still says it writes the elements of `a`. Strict mode told a call by the spelling `__U__`; it now asks what the name is: a name the function binds or a field is no call (`strict bound names`), a function of the program, as written or with spaces, or a built-in is (typecheck.md, `strict ident call err`).
- 1.1.28 source (2026-12-09): the end of step 2. A name the reading leaves as it is resolves in the scope of the body: the table of each body keeps a mark for every function and field of a module it does not see (`seen entries`; fields are in the map of declarations since `with field scopes`), and such a name is that module's, not imported (`scope checked`). Up to 1.1.27 a word that the module pass left for joining (inventory 1.6), and every field, were found among the declarations of the whole program (FINDINGS A73, A74). Inventory 1.3-1.5 stay as the spelling of unique internal names (`mk.name` for a name two modules declare); the scope decides the reading, as rule 1 says. 2.16 is one rule (`op word`). Not chosen: marking every bare word in the module pass as not imported when a module not seen has it (the words of a longer name in scope that the module pass does not join, in a function value or around an operator, would stop building); one table of names per module (the reasons given for 1.2).
- 1.1.29 source (2026-12-09): step 3. The built-ins are one registry, the module `builtins` (ADR-0033), the last tier of every scope: the parser's three lists of built-in functions (inventory 4.1), its lists of built-in types and constructors read before the scope (4.2) and its reserved words (4.3) are gone. A built-in is read as any name (2.5: the branch of the built-ins in `norm call` is gone); a type or constructor of the program comes before a built-in one; an internal form (`:x:`, `__x__`) is known by its spelling. A `_` written in the name of a built-in is part of its spelling, the last exception to rule 4 (`str_len` names nothing; ADR-0033 rule 5); the helper functions the compiler keeps as source text now call the built-ins with spaces. Not chosen: keeping `str_len` as a second spelling of `str len` (two spellings of one name, what rule 4 removes); a check that the old lists agree (each new built-in is still written several times).
- 1.1.32 source (2026-12-09): step 4, one reader. The parser keeps a body as written: operands and operators side by side (`ESpine`, `EOpMark`), and an operator where an operand is expected is a mark, not a parse decision. The module pass reads it once, in the scope of the body (`rd read`): at each place the template that fits with the most words is the name; two different names that fit with as many words stop the build; a template whose words are written in another order than declared stops it too (`rd misplaced`), unless they are written side by side as the template has them, which is the name written whole with its operands missing (`xs map twice of`). What no name takes is an operand or an operator, and the operators are applied by their level after (`rd prec`; the levels and the prefix operators are one table, `mark level`, `mark prefix`, `mark unary`). `not`, `and`, `or`, `xor` are in that table as any operator is, and a name may contain them (`hold _ xor`, `is chan or agent param ty`): the reader does not know any of them by name. The normalization reads no name any more (inventory 2.2-2.9, 5.1 and the word map 1.6 are gone). Why not keep the normalizer's reading and fix its cases: each of its tries (mixfix, infix, fallback over all the words) was a rule for the reports that made it, and the order of the tries decided the meaning (A61, A62). Why not read in the parser: the parser does not know the names in scope.
- 1.1.68.50 source (2026-12-14): the normalization looks up every canonical name in one table of the program (`norm fndef list`), not in a table each body made from the entries whose words it has: the words of a name are those of its base name, without its module, so a body that says a name n modules declare took n entries, and n such bodies cost n times n (FINDINGS E66). The compiler it builds is the same byte for byte.
- 1.1.32 source (2026-12-09): the reader and its edges, found when the compiler was first built by itself with it. (a) The operands of a constructor, a local or a name with a dot are read by the same reader (`rd read operands`): `TyTensor u8 elem ty []` has two operands; `scope name run` kept the words as written for the normalizer to join, and nothing joins them now. (b) `agent`, `send` and `ask` are forms of one word: a declared name that starts with that word and fits is longer, so it is the name (`agent fn rows`); the word inside a name is a word (`rd read form run`: the form takes what follows up to an operator only when no name takes the word). (c) `a -> f x _` puts the value at `_` (docs/lang/spec.md, pipelines): the stage is read as written and the value goes in its place, not first. (d) The rule of 2026-12-08 reads `env binds body` in the compiler as the imported name `env binds`; the compiler's local `binds` is renamed `wbinds` (a program follows the rule; the rule does not bend for it).
- 1.1.32 source (2026-12-09): `map`, `||map`, `filter`, `||filter`, `fold`, `seq map`, `par map`, `seq filter`, `par filter` are built-in operators with the collection first (ADR-0033 point 4): the reader no longer turns their operands around (`is combinator builtin`, `rd moved back`, `rd drop moved slot` are gone). `map f in x` and `||map f in x` are the templates `map _ in _`, `||map _ in _`. The calls written function first in the compiler, the tests and the book (`map f xs`, `fold f init xs`) are written with the collection first.
- 1.1.32 source (2026-12-09): inventory 1.2. The normalization reads no scope: after the module pass every name is canonical, one declaration of the program, so its facts are looked up by that name (`arities for wset` is an index of the entries whose words a body has). The filter by the modules a body sees (`seen arities`, `seen entries`), the late mark of words of modules not seen (`scope checked`, `unseen name`) and the record of each function's module that fed them (`RReadScopes`, `read scopes`, `module sight`, `field decls`, `lambda scopes`) are gone: the module pass gives `__unimported__` to a word no tier has, and no word reaches the normalization unread. `x out` was the one name the normalization still joined (`x_out` among the functions of the whole program): the module pass reads it, the longer name first (`rd out is name`). Why not keep the filter as a second check: two passes that decide scope can disagree, which is what A61 and A62 were.
- 1.1.32 source (2026-12-09): inventory 1.4 and 5.3. What a name means is the lookup in the tiers of its body, for functions, fields, types and constructors alike; a name that one module of the whole program declared is no longer kept as written without that lookup (the result was the same only while the program had one such name; the maps of the program decided it). The maps of the program are kept for the message alone: when the scope has no such name, a built-in is itself, a name some module declares is `__unimported__` (the error names the module), any other is left to the phase that needs it (`scope or diagnose`). The own tier is an error when two of its keys have the name, as the others are (`select tier hits`; it took the first). The field of the module context that held the modules seen (`ctx vis set`) fed only the shortcut and is gone.
- 1.1.32 source (2026-12-09): inventory 5.4 and 5.5. The exports are followed to their end: each step goes on from the modules not yet asked, so a cycle ends without a count (`exported from` stopped after 16 steps, `through hops` after 3, and `m6.Deep` through six exports did not build). An alias is the module's own: `import shapes as s` is `mk.s` and nothing else, so another module that writes `s.Sq` does not build (the alias was also kept bare for every module, and `expand mod alias` fell back to it). `a.C` is `C` among the names of `a`, directly or through what `a` exports, as a type is; the lookup in the scope of the body, which a name said with its module does not need, and its fallback to the direct map when it was ambiguous are gone (`resolve ctor dot fallback`). Second readers of patterns and type texts that nothing called (`rewrite pat`, `resolve ctor ident`, `rewrite type str`, `resolve one type step`) are gone with them.
- 1.1.32 source (2026-12-09): inventory 5.2. A second declaration of a canonical name in a library is what it is in a program: it adds constructors to the type of its patterns, or the build stops ("duplicate function definition"). Up to 1.1.31 the second one in a library was dropped and the first won without a word, a rule of its own for libraries. It is not needed: the loader reads a module once by its import (`append rglib if unseen`), so a library brings no second copy, and a library that declares a name twice is the same mistake as a program that does.
- 1.1.32 source (2026-12-09): inventory 3.4. `e -> v` at the end of a statement is decided once, in the scope of the body, by the reading itself: it names a value when no name of the scope takes `e` as its first operand and is `v` (`rd piped hits`, the reading `e -> f x` gets; a field counts, its getter takes the record), and the module pass writes the statement `v = e` (`pipe binding`). The rule is the user's and FR-COMP-014's: `a -> f` makes `a` the first operand of the function or operator `f`. Not chosen: keeping "named again later in the block" (it made `x + 2 -> tagval; tagval * 3` a binding next to a function `tagval`, a reading by what comes after rather than by the scope) and the exception for `echo` (a word of the grammar, `begins statement` in the registry, says it). The normalizer no longer decides; the spelling step spells the target as a binder, which is the spelling of the function too (row 1.7).
- 1.1.32 source (2026-12-10): the operands of a constructor are read as the operands of any name (`rd read operands`): `W1 7 step` is `W1 (7 step)` by rule 2 (what is written before a name is its first operand), and `PoolMsg my worker 5 1 5` gives `5 1` to `my worker`. A function passed as a value is written in parentheses (rule 3): `W1 7 (step)`, `PoolMsg (my worker) 5 1 5`, as `agent (prun) s0` is. Up to 1.1.31 the words after a constructor were taken one by one, without the reading, so the same words meant one thing after a constructor and another after a function. Cases rewritten: records/generic_record_with_parameters_inside_other_types, adts/function_type_in_a_type_gives_a_pair.
- 1.1.32 source (2026-12-10), after the gate of 1.1.32 (two faults of the one reader, found by `run-parse-time.sh` and `run-modules.sh`). (1) Each reading took the names of the whole body (`ctx for function`), and at each place of a call it went through that table several times; a body of n calls of n modules read n times a table of n names: names offered by export, 400 modules 39 s, 200 modules 10 s (1.1.31: 5 s and 2 s). Now each reading takes the names of the scope whose words are all words of what it reads, from the tree of words of the program (`rd tab`): 3.9 s and 1.7 s. `ctx for function` and the field of the scope in `RModCtx` are gone. (2) A call of a name of several words of a module not imported (`inner value`) became `inner` of `value`, and the message said "undefined function 'inner'": the reader builds that application itself, and the look-up of names not imported (`unimported join`) saw only the head after `ctx program names` left the context. Now an application whose head is no name of the scope and no local is read against the names of the whole program, the longest that starts at the head (`rd known units`, `unimported longest`): the type checker says that `inner value` is in a module this one does not import. Only where nothing of the scope fits, so a name not imported does not change how a body is read (rule 1).
- 1.1.32 source (2026-12-10), RG-130 (FINDINGS A82). The pattern of an alternative is kept as an expression until the alternatives are lifted (`__alternative__ [pattern, condition, result]`), and the module pass rewrote it as one: since the operands of a constructor are names (above), `| Box t =>` read `t` as a function `t` of the program. The pass now turns it back into a pattern, rewrites it as the head of a clause is rewritten (`rewrite pat ctx`), and its names are locals of the condition and the result, as the names of a clause head are of its body. Not taken: renaming the binders, or leaving names of patterns out of the reader by a list of exceptions; a pattern binds, it is not read (rule 1 reads expressions).
- 1.1.34 source (2026-12-10), RG-130 second part (FINDINGS A89). Rule 1 was a condition in one way of reading (`rd hit declared`), and four passes after the reading compared names as text, so a local named like a function was still taken for it: the operand read before a name (`at_hash t` read as `t at_hash`), the inlining of the lowering (`apply double n = double n` inlined the function `double`), the form `out`, a pipe into a parameter. The rule is now in the two places that know the locals, and nowhere else: (1) the table of names a reading uses has no name of one word that is a local (`rd tab`), so no way of reading, present or later, can find the function it hides; (2) an application of a local is written as an application of a value (`__chain__`) by the reading (`rd apply`, `rewrite call scoped`) and by the normalizer for pipes (`norm pipe step`), so no pass after them sees a local under the name of a function. Not chosen: the condition copied into each way of reading and each later pass (the inliner, the fusion, the analysis of FR-COMP-040) — that is the copy that failed, and every new pass would need it again. A word of a form (`agent`, `send`, `ask`, `out`) is that form only where no local has its name (`rd is form`).
- 1.1.37 source (2026-12-10): the keywords and the names are told apart by one rule, the place of the word (docs/lang/spec.md, keywords and names): `fn`, `op`, `hardware`, `import` and `type` are keywords only as the first word of the line that declares with them (`classify placed word`, the lexer), as `import` and `do` already were; the parser no longer takes `type` as a name in each of its places. `not`, `and`, `or`, `xor`, `otherwise` and `mut` never name anything. Up to 1.1.36 `inc fn = fn + 1`, a field `fn: Int` and a local `hardware = 4` were refused while `fn = 4` was a local (FINDINGS E22).
- 1.1.38 source (2026-12-11): a name written with its module is read by the one reader (FINDINGS E18, A57). It is a word (`rd is module word`), and the names of that module are in the table of the reading with their templates (`rd qualified entries`), so rules 2 and 3 hold for it as for a name written alone: `m.scale twice k` calls `scale twice`, `m.scale (twice)` calls `scale`, and `g twice = m.scale twice` stops the build by the type of the call. The alias of a module is known to the reader (`module prefixes of`, the thirteenth field of `ModCtx`). The pass that joined the words after a qualified name, locals included, without templates (`try consume mod words`, `select mod words`) is gone. A `where` binds its names wherever it stands (`norm where`, FINDINGS E19).
- 1.1.42 source (2026-12-11): the fields of the program are names of the reading, as its functions
  are (`scope field entries` in the table of `rd tab`), so rule 2 reads `doc title` as `title doc`,
  as it reads `s low` and `doc -> title` (FINDINGS A136; FR-COMP-014 point 1, amended to arity 1 and
  fields). Up to 1.1.41 the table held the functions alone: a field counted after `->` (note of
  1.1.32) and not after its operand, one rule read two ways. Not chosen: a pass that turns a call of
  a local followed by a field into a field access (a second reader, which this decision removed).
- 1.1.42 source (2026-12-11), the table of a reading. Rule 1 says a name the module cannot see does
  not change how a body is read; the table kept every declaration of the program whose name resolved
  from the module, to whatever declaration, so a function of one operand of a module the program does
  not see read `echo (two) foo` as `foo (two)` (FINDINGS A137). Now it keeps the declarations its
  names resolve to, by the tiers of rule 1 (`resolved entries`). And rule 3 says a word in
  parentheses is never a word of a name outside them: the table takes the words of the items, not
  those in parentheses, which their own reading reads (FINDINGS B29: a line of N calls in parentheses
  joined by `+` cost the square of N). Not chosen: a table for each module made when its context is
  made (every module would walk every declaration of the program, the cost B28 removed).
- 1.1.43 source (2026-12-11), rule 2 at the head of a call (FINDINGS A138). A value before a name that
  takes it as its first operand is that operand whatever follows the name: `w low up` is `low w`, then
  `up` takes it. Two places of the reader read otherwise. (1) A value followed by a name written whole
  was its callee (`w (low up)`), unless the template with the value first was longer; that is the
  first reading of rule 2, a template with its first word here, for a head that has one, and a local,
  a literal or a value in parentheses has none: only a constructor, whose fields are its operands and
  which the table does not hold, keeps it (`rd callee by form`). (2) After a call, a name took the
  operands written after it, or was the function as a value; the chain of FR-COMP-014 point 1
  (`x f a2 ... aN` is `x -> f a2 ... aN`) now comes first when its name has as many words or more
  (`rd read named`): `w low up low` is `low (up (low w))`, and two calls side by side are two values
  only in parentheses, `echo (f x) (g y)`. Everywhere else the reader already read so:
  `k x low` was `k (low x)`. Kept: a value before a name with no operands is its callee (`on the
  answer`, case `a_parameter_before_a_name_alone_is_its_callee`), since no name takes it. Not chosen:
  the declared type of a parameter to tell a function from a value (a local bound by `=` has none, and
  the reading does not use types); the error "read two ways" for every local head (it would stop
  `w low up`, which FR-COMP-014 reads one way).
- 1.1.44 source (2026-12-11), the head of a call by what it is (FINDINGS A139, found by the gate of
  1.1.43). Point (1) of 1.1.43 kept only the constructor as the callee of a name written whole after
  it, so a name whose template has an operand, read at the head as its call (ADR-0033 point 4), became
  that name's operand: `map double [1, 2]` was `double map`, and `plus double 3 4`, 10 in 1.1.42, did
  not build. The head is the callee when it is a name that takes operands: a constructor, or a name
  of the table of the reading, not a local, whose template has an operand (`rd name takes operands`).
  What follows the callee is its operands, read as a reading of their own (`rd read callee`): point
  (2) of 1.1.43 let the next name take the callee as its first operand, so the first cause alone
  did not explain `double plus`.
  It is an operand when it is a value: a local, a literal, a value in parentheses, a name without
  operands (`greeting low up` is `up (low greeting)`; 1.1.42 read `greeting (low up)`). Not chosen: a
  list of the built-in operators that may stand at the head (the rule is what the name takes, for
  the program's names as for the built-ins).
- 1.1.46 (2026-12-11): rule 1 for built-in constructors. A built-in type is the last tier, and the
  checker binds the constructors of the whole program by their spellings, so a built-in constructor
  that a type of the program also has is written with its type by the module pass (`ctor in scope`:
  `Timeout.Timeout`, `Maybe.Some`), and the checker binds the built-in one by that spelling only
  (`builtin typedefs hidden by`). Up to 1.1.45 both were the name alone and the order of the bindings
  chose (ADR-0039 rule 7, FR-COMP-013 point 3, FR-COMP-045 point 7). The members of a union are read
  in the scope of its declaration by the same tiers (`with members`, ADR-0039 rule 1).
