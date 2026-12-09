# Inventory: the special cases of how names are read

Taken on 2026-12-08 from `src/main/ridgun/lib/parser.ridgun` of 1.1.25 (and the readers of its markers in
`typecheck.ridgun`). It was made after FINDINGS A61 (RG-128) and A62 (RG-129). Each row is a mechanism
that decides what the words of a body mean. Some rows follow a general rule (G). Others stand where a general
rule should be (C): a rule for one case, a hand-kept list, an order that decides, or a fallback that tries another
reading when the first one fails. Line numbers are those of 1.1.25.

How it was read: two readers went through the code by halves, one for the words-to-names pass and one for the
module pass. The rows marked *checked* were also run as small programs with 1.1.25 (`~/.cache/ridgun-tests/rg128`,
`rg129`, `rg129/inv`). The other rows come from reading the code.

## 0. How the reading works today

1. The parser reads a body as a list of words (`EVar w`).
2. **The module pass** (`resolve scoped state`, 6217; `rewrite expr`) resolves the words for the module the body
   is in. Most words are resolved **one by one**. A word that two modules of the program define becomes `m.word`.
3. **The normalization pass** (`normalize fns`, 4298) runs later. It joins words into names (`digits end` →
   `digits_end`) and builds calls. It reads **one table of the whole program** (`collect fn arities`,
   `build prep trie`).
4. A declaration with two or more lower-case words is an operator (docs/lang/spec.md, "Polymorphic Type
   Variables"). That holds for `fn :: digits end String Int` too. Its template (which positions are words and
   which are operands) is used for clause heads, but it is dropped from the `FnDef`. So the normalization does
   not know where the operands go. It skips any word that does not fit as an operand.

The two passes do not agree on what a name is. The module pass protects the words of long names with several
rules, and each of those rules was written for one report. That is where A61 and A62 come from.

## 1. Which names a body sees

FR-COMP-012 point 3 says: in module M, a name is found among M's own names first, then among its direct
imports, then among its transitive imports; names of modules M does not import are invisible and SHALL NOT
change how a multi-word call in M is read.

| # | Mechanism | Where | Kind | Instead |
|---|---|---|---|---|
| 1.1 | The tiers: own, direct, transitive, prelude (`own mods of` 5066, `direct imports of` 5093, `trans imports of` 5116, `compute mod ctx` 5464, `lookup in mod scope` 5143, `select tier hits` 5129 → `__ambiguous__`) | module pass | G (FR-COMP-012). It is asked only for names marked `__multi__` (1.4). | The rule for every name. |
| 1.2 | The table of arities: every function, constructor, record and field of the **whole program** (`normalize fns` 4298, `collect fn arities` 3031, `build prep trie` 3131, `arities for wset` 3266) | normalization | C: whole program. *Checked*: A61 fails when the main file does not import the module that defines `digits end` (v5). | One table per module, from the tiers. Done in 1.1.28 source: the table stays one, but each body reads only the names its module may read, by the rule of the module pass (`seen arities`, FINDINGS A68). |
| 1.3 | Collided names: a name that any two modules of the program define (`collect collided fns` 4986, `…types` 4886, `…ctors` 4998, `…fields` 4945, `collect field fn collided` 4920) | module pass | C: whole program | Two definitions matter only when M sees both. 1.1.28 source: kept as the rule for unique internal names (a name two modules declare is `mk.name` inside the compiler); which declaration a word means is decided by the scope, not by this list (checked: a name in a module seen and in one not seen, a type, a field next to a function; FINDINGS A73, A74 closed the leaks). |
| 1.4 | The maps from a base name to its one module, or `__multi__` (`build single mod map` 5282, `mark collided multi` 5264, `build ctor single map` 5301). A name single and visible is kept bare without a lookup (5426, 5621, 5688, 5784). Constructors of exported types are always `__multi__` (5293, no comment says why). | module pass | C: whole program, and a shortcut | The lookup in scope alone decides. 1.1.28 source: kept as a shortcut that gives the result of the lookup: a name single in the program is unique, and a module that does not see it gets `__unimported__`. The constructors of library types (the flag is `in_lib`, not `export`) always take the lookup. |
| 1.5 | Canonical names: a collided name is `mk.name` in every module, also in a module that sees one of them (`canon scoped name` 5024) | module pass | C: whole program | The name of a declaration is its module key and its name; the reader's scope decides which one a word means. 1.1.28 source: so it is; only the spelling of names that no other module declares stays bare. |
| 1.6 | The word map: each word of each function of the program → its module, `__multi__` or `__builtin__` (`build fn word mod map` 5344, `build builtin word mod map` 5338, `scope has word part ctx` 5741) | module pass | C: whole program, one word at a time | Goes with section 2. 1.1.28 source: it only says whether a word is a word of a name in scope, so the module pass leaves it for the normalization to join; a word left alone after the reading resolves in the body's scope (`scope checked`, FINDINGS A73), so a module not seen no longer changes it. |
| 1.7 | `_` in a name is encoded `__U__` unless the name is a field of **any** type of the program (`encode all scoped fns`, `should encode base underscores`) | module pass | gone in 1.1.28 | A `_` written in a name is part of its spelling in every name: functions, fields (`encode scoped types`) and locals at their binders (`encode binder`, `encode pat`); a read of the elements of a tensor `a_k` is `a__S__k` (`one letter read at`). Only the subscripts of a local tensor and the built-ins keep a written `_` (the built-ins go with step 3). FINDINGS A71, A72. |
| 1.8 | `not` and `with` made into name words where they follow a declared name (`soften name keywords`) | tokens, before parsing | gone in 1.1.28 | `not` and the words after it are read in the scope of the module by both readers, the longer name first; `not (...)` and `(not)` are the negation; `with`, a word and `=` is the record form by syntax (ADR-0031 rule 4; FINDINGS A69, A70). |
| 1.9 | Library functions whose words appear nowhere are dropped (`prune unreachable lib fns` 4861) | module pass | G (an over-approximation). It runs before 1.3, so it changes which names collide. | Keep; with 1.3 in scope, it no longer changes a reading. |

## 2. How words become one name

| # | Mechanism | Where | Kind | Instead |
|---|---|---|---|---|
| 2.1 (gone in 1.1.26: calls are matched by template, `shape fits name`) | The template of a multi-word declaration is dropped; any word or expression that does not fit is taken as an operand (`can complete op` 3540). *Checked*: `pick "abc" end 3` calls `pick end` (A61 v7); `add to 3 5` calls `add Int to Int` (gives 8). | normalization | C | A call matches the declared template: words and operands in their places. |
| 2.2 | Mixfix extraction, greedy, left to right (`extract mixfix call` 3555, `extract mixfix start` 3550). Only the first word is checked against the locals. *Checked*: A61. | normalization | C | Matching the template, in scope; a local is never a later word of a name. |
| 2.3 | Looking ahead for a longer name (`has longer arity prefix` 3601, `has longer arity in rest` 3593: `idx == 0 or rest > 0 or arity == idx`) | normalization | C: heuristic | The longest template that matches. |
| 2.4 | Tries in a fixed order: a known head; mixfix from the head; infix; mixfix over all the words (`norm call with cands` 4114). Then the fallbacks: `norm call mixfix fallback` 3703, `reduce postfix spine` 3695 (any word with arity > 0 takes everything before it), the same chain for lists without a head (`norm call chain*` 4070-4107). | normalization | C: order and fallbacks | One reading: the words of the scope's templates, longest first. |
| 2.5 | `norm call` (4138) handles fixed heads, in order: `__lambda__`, `__pipe__`, `agent`, `send`, `ask`, `map`/`\|\|map`, `fold` (not `filter`), the built-ins, `__chain__` | normalization | C: list | Built-ins are ordinary names of the last tier; only real syntax is special. 1.1.29 source: the branch of the built-ins is gone, a built-in is read as any name (ADR-0033 rule 2); an internal form keeps its arguments (rule 3). The heads that stay are forms of the grammar: `__lambda__`, `__pipe__`, `__chain__`, `agent`, `send`, `ask`, and the forms of `map` and `fold` that docs/lang/spec.md gives (`map f in xs`, the two orders of the operands of `fold`). |
| 2.6 | A binary operator parsed first is undone when its words form a known name (`op name word` 4155, 10 operators; `flatten mixfix rhs` 4168; `can absorb mixfix conj` 4180); `not x …` read again as a name (`can lead mixfix` 3572); `x out` becomes `x_out` (4253) | normalization | C | Names are read before operators, from the templates in scope. |
| 2.7 | Words of a function given as a value: the longest declared name of the leading words (`collapse fn ref args` 3353, `longest joined words` 3332); joined only when there are more arguments than the arity (`maybe collapse args` 3357) | normalization | G (longest match), but over 1.2 and without a check of locals after the first word | In scope, with the locals. |
| 2.8 | `x f a …` with `x` on the left (`reduce infix try op` 3804, `consume op words` 3798) | normalization | G (FR-COMP-014 point 1); the joining is C, with no check of locals | Template with operand 1 = `x`. |
| 2.9 | Echo arguments: each word with arity n takes the next n (`fold echo args` 3585) | normalization | C: for `echo` only | Same reading as everywhere. |
| 2.10 (gone in 1.1.26: the head is one whole name; names of several words are read by `scope join`) | The module pass joins adjacent words of the call head, longest first (`try consume scoped words` 5898, `finish scoped mod call` 5862), but only when a word is marked special (`call candidates in special set` 5929) | module pass | C: only adjacent words, only with the mark | The one reading of section 2, done before the resolution. |
| 2.11 (gone in 1.1.26: `scope name run`, the longest name in scope, no limit) | Up to 4 plain words among the arguments that name a function in scope are left as written (`arg name words` 5813, k = 3; `rewrite arg list` 5825) | module pass | C: "ColdGrid report 2026-11-19, case 3" | Same. |
| 2.12 (gone in 1.1.26: `unimported join`, the same extraction over the functions of the whole program) | Words of a name that only an unimported module has are joined to find it (`try consume unimported words` 5853, `finish unimp mod call` 5834) | module pass | C | A name not found in scope is not imported; nothing else to try. |
| 2.13 | A word is given `__unimported__` only when it is no word of a name in scope; 19 words never are (`resolve lower ident` 5759, `is mixfix reserved word` 5701) | module pass | C: list. *Checked*: A62. The lookup of the word alone comes first, so `text` becomes `one.text` before this rule is asked. | Same. |
| 2.14 | A field is never a joined name (`has word prefix`, `field markers of`, `lookup word arity`) | normalization | gone in 1.1.28 | A field with `_` is spelled `__U__`, a joined name never is; a field of one word is no name of several. |
| 2.15 | A name written with `_` takes the function when the field of that name is not in scope (`head as written`) | module pass | gone in 1.1.28 | Every written `_` is encoded, so a name reaches the module pass spelled as its declaration. |
| 2.16 | Operator signs put into the word set of a function (`collect expr ident words set`) | normalization | G in 1.1.28 | One rule: every operator of a body adds the word it is in a declared name (`op word`, the signs and words `scan op header` accepts); the 15 clauses of one list are gone. The word set selects the entries a body may need; it does not decide a reading. |

## 3. Locals

| # | Mechanism | Where | Kind | Instead |
|---|---|---|---|---|
| 3.1 | Parameters, `where` names, statement names and lambda parameters are locals (`bind pat local arities` 3271, `bind where local arities` 4269; in the module pass, 5748) | both | G (lexical scope) | Keep: the first tier. |
| 3.2 | A local that is the first word of a longer name in scope does not stop that name (`has arity prefix loop` 3315, `local head call` 5887). *Checked*: `g list = list kind 4` calls `list kind`. | both | Written in docs/lang/spec.md ("The first word of a multi-word call may also be a local"), "Solstice report 2026-11-10" | Keep it as one rule, said once, for the first word. |
| 3.3 (gone in 1.1.26: `longer name or operand`, `__group__`) | A local as a later word of a name is not checked (2.2, 2.3, 2.7, 2.8, 2.10). *Checked*: A61. | both | C (missing) | A local is never a later word of a name. |
| 3.4 | `e -> v` binds `v` or calls it, by guesses: not a built-in, arity ≤ 0, or named in a later statement; `echo` an exception (`is pipe var target` 4215, `is scoped pipe var target` 5968) | both | C: heuristic | Not settled here: a decision of the language. |
| 3.5 (gone in 1.1.26: a local head that starts no name in scope is a call of the local) | After a local head, the next word is read as a call head, except `with`, `and`, `or` (`rewrite local call args` 5874) | module pass | C: list | Same reading as section 2. |

## 4. Built-ins and other hand-kept lists

| # | Mechanism | Where | Kind | Instead |
|---|---|---|---|---|
| 4.1 | Three lists of built-ins that differ: `is std builtin` 3373 (about 144 names), `std builtin arity` 3928 (125 clauses), `builtin arity entries` 3016 (read by `builtin arity map of` 4394 and the word map). Read in about 10 guards. | parser | gone in 1.1.29 | One table of built-ins: the last tier. | The registry (src/main/ridgun/lib/builtins.ridgun, ADR-0033): 153 functions; the 19 internal forms that `is std builtin` held are known by their spelling. |
| 4.2 | Names never resolved: `is builtin or poly type` 5352, `is builtin ctor ident` 5594, `is special top fn` 4776; a lookup that finds nothing gives the bare name when it is a built-in (`lookup scoped ff t3` 5653) | module pass | gone in 1.1.29 | Same. | A type or constructor is looked up in scope first, the built-in tier last (`builtin tier type`, `builtin tier ctor`); a one-letter type is a type variable (`is type var`); `is special top fn` is `main` or an internal form; `lookup scoped ff t3` is the last tier, read from the registry. |
| 4.3 | `is mixfix reserved word` 5701 (19 words), `is infix comb word` 4056 (7 words, repeated inside `reduce infix steps` 3812), `is stmt only starter` 1712 | parser | gone in 1.1.29 | Words of the syntax come from the grammar; the rest are names. | One table, `is grammar word` (13 words a form reads), and `begins statement` (`echo`, `send`, `ask`), in the registry; `receive`, `stop`, `from`, `through`, `timeout`, `alive` are words of built-in names. `is infix comb word` stays in the parser: the heads read in a chain after an operand (the collection combinators of docs/lang/spec.md, and `send`, `ask`); to move to the registry with the facts of those functions (TASK-0118). |

## 5. Order and limits

| # | Mechanism | Where | Kind | Instead |
|---|---|---|---|---|
| 5.1 | Entries of arity 0 are put first, because `lookup arity` takes the first hit (`filter zero arities` 3090) | normalization | C: order | Names are one per scope; no order needed. |
| 5.2 | A second definition of the same canonical name is dropped, unless it adds constructors (`merge fn def scoped fast` 4705) | module pass | C: order | Canonical names unique by module key (ADR-0030). |
| 5.3 | In the own tier, the first key wins without an ambiguity check (5145, 5404, 5683) | module pass | C: order | Ambiguity is an error in every tier. |
| 5.4 | Limits: 16 steps for the transitive imports (1.1); 3 steps of re-export (`through hops` 5374); 4 argument words (2.11) | module pass | C: numbers | The closure, with no limit. |
| 5.5 | `a.x`: the alias is looked up as `mk.a`, then as `a` alone (`expand mod alias` 5043); a constructor `a.C` that is ambiguous takes the direct map (`resolve ctor dot fallback` 5600) | module pass | C: fallbacks | The alias of M only; `C` among the names of `a`. |

## 6. What reads the markers

`__ambiguous__` and `__unimported__` are read only by the error messages of `typecheck.ridgun` (1064, 1069, 1757,
2286-2287): G. `__none__` (6164, 6191) is the empty value of a cache, not a name.

## 7. Counts

39 mechanisms (two rows that were the same mechanism, seen from the two passes, are one row here).

| Kind | Rows |
|---|---|
| G: a general rule, kept | 1.1, 1.9, 2.7 (scope apart), 2.8 (scope apart), 3.1, 3.2, section 6 |
| C: reads the whole program instead of the scope | 1.2-1.8 (7) |
| C: one case, list, order, fallback or limit | 2.1-2.6, 2.9-2.16, 3.3-3.5, 4.1-4.3, 5.1-5.5 (25) |

The 32 C rows come down to three general rules:

1. **Scope.** A body sees its locals, then its module's own names, its direct imports, its transitive imports,
   and the built-ins last, as one tier with one table. Nothing else in the program changes how it is read.
2. **Templates.** A name of several words is matched by its declared template, with words and operands in their
   places. The longest match that fits is taken, a local word too; a word in parentheses is an operand. A local may be the first word,
   as docs/lang/spec.md says.
3. **One reading.** Words are joined into a name once, in that scope, before the name is resolved. The whole
   name then goes to its declaration by the tiers. Two declarations in one tier are an error in every tier.

## 8. Open questions for the ADR

- Must a call follow the positions of its template? spec.md says the words of an operator "must appear at call
  sites", but not where. 1.1.25 accepts `add to 3 5` for `add Int to Int`. Rule 2 above says yes. A program that
  writes words out of place would stop building.
- 3.4 (`e -> v`) is a decision of the language. It is not part of these rules.
- The code between 8700 and 9054 (`map has base ident`, `fn map has vis word part`, the forms of
  `resolve one type ident` and `resolve ctor ident` without `ctx`) seems to have no caller from outside that
  range. Not checked whole; to settle with the code that the rules replace.
