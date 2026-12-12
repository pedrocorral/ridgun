---
id: ADR-0025
title: Each operator has one meaning, pattern alternatives follow `->`, the optional type is `Maybe`; old forms are refused
status: accepted
date: 2026-12-05
supersedes: []
affects:
  - FR-COMP-038
  - FR-COMP-003
  - FR-COMP-024
  - src/main/ridgun/lib/front/read/parser.ridgun
  - src/main/ridgun/lib/front/check/typecheck.ridgun
  - src/main/ridgun/lib/middle/lower/compiler.ridgun
---
# ADR-0025 — Each operator has one meaning; old forms are refused

## Context
- `=` bound a name and also gave the result of a guard (`| c = e`, since 1.0.99).
- Ridgun had no way to choose by pattern inside an expression. Lambdas could not take a pattern.
- The owner set out the notation on 2026-12-05: guards and alternatives with `=>`, a value flowing into alternatives with `->`, alternatives in parentheses as a function, and `Maybe` / `Nothing` / `Some`.

## Options
1. **Guards and alternatives with `->`.** `->` is the pipeline: a condition with a pipeline would be ambiguous, and the arrow would get a third meaning.
2. **Guards with `:`.** `:` builds lists (`g:gs`) and separates a field from its type.
3. **A keyword before the alternatives (`pattern v =>`, `fit v =>`).** Works, but adds a word. `v ->` says the same with the meaning `->` already has.
4. **`=>` for guards and alternatives, `v ->` before alternatives (taken).** `=>` already means "gives" in signatures and lambdas. A lambda inside a condition is in parentheses, so the first `=>` outside parentheses ends the condition.

For the optional type:
- `Option` / `None` / `Some` (ML family) and `Maybe` / `Nothing` / `Just` (Haskell) were compared word by word. `Maybe Int` reads as English, `Nothing` is as clear as `None`, and `Some` is clearer than `Just`. `Something` was the exact opposite of `Nothing` but long; `Value`, `Present`, `Found`, `Got` did not pair with `Nothing`; `Void` collides with `()` and means "invalid" in English. Taken: `Maybe` / `Nothing` / `Some`.

For old code:
- **Accept the old forms for a while, with a warning.** Two forms of each thing to keep in the compiler, the docs and the editors.
- **Refuse them (taken).** The owner: backward compatibility is a maintenance problem, and there are few users to keep. The message of each refusal says what to write.

For a guard block that does not cover every case (decided 2026-12-05, after 1.1.0 was committed):
- Before, a clause whose guards all failed passed silently to the next clause. Then `=` did not always give a value, and the logic hid in the order of the clauses.
- **`and` in a clause head (`f (FzD out leaf) j and out == j = leaf`). Rejected, and not to be proposed again.** Three reasons:
  1. It collides with mixfix operators. Their clause heads use the words of the operator name, and `and` is one of them: `op :: clamp Int between Int and Int` has the head `clamp x between lo and hi =` (also in libs `math` and in `stable`). A condition `and` there would make the head ambiguous.
  2. It keeps the fragmentation. A block of three guards would become three clauses, each repeating the same patterns: more clauses and longer code, the opposite of the aim of 1.1.0 (fewer functions, each more expressive).
  3. The logic still depends on the order of the clauses: to know what happens when a condition is false, the reader must look through the clauses that follow.
- **Alternatives only (taken).** A guard block ends with `| otherwise => result`. A condition that chooses goes on an alternative (`| pattern and condition =>`), and every case, the last one included, is written in one place. Alternatives have no operator name in their pattern, so there is no collision.
- The case that takes every remaining value is written `otherwise`. `_` as a whole alternative is refused; `_` inside a pattern (`(_:ts)`) stays: it is a part with no name, not "every case".

## Decision
- Option 4, `Maybe` / `Nothing` / `Some`, old forms refused.
- Alternatives in parentheses are lifted to a function, as a lambda is.
- `|.` kept its meaning (it closed a nested block) up to 1.1.10; from 1.1.11 the column of a line ends blocks and `|.` is not part of the language (FR-COMP-041).
- A condition on an alternative is written `| pattern and condition => result` (added the same day). `if` and `when` were not taken: function names are written with spaces (`verify strict if enabled`), and a new keyword would break the names that hold that word. `| pattern | condition` was not taken: `|` stays the start of a branch. `and` already means that both must hold.
- A guard block covers every case: it ends with `| otherwise => result`. A block that can fall through to the next clause or alternative does not compile. A condition is never written in a clause head (see the three reasons above).
- The alternative for every remaining value is `| otherwise =>`; `| _ =>` does not compile.
- Version 1.1.0; the rule that a guard block ends with `otherwise`, and the refusal of `| _ =>`, in 1.1.1.

## Consequences
- All guards and all uses of `Option` / `None` in this repository and in the book are rewritten.
- Other projects (libs, Solstice, Vonkeep) adapt: the note for them is in `/tmp/ridgun-compiler/notas-compilador.md`.
- The editors' colours and the agent skill `implement-code-ridgun` show the new forms.
- Tests: TS-COMP-038, the cases of `tests/cases/alternatives`.

## As built (1.1.1)
- The parser gives every guard block to `complete guards`: one without `otherwise` gets a last guard whose result is the error, so each block is reported with the name of its function. `| _ =>` is read and its result is the error. The switch of a first step was not needed: the sources rewritten into alternatives build with the compiler of 1.1.0 and a fix of it (the names an alternative binds were taken for function names by strict mode), and that compiler built the first one with the rule.
- About 340 blocks of the compiler and of `stable` fell to the next clause. A falling clause was merged into the first later clause that takes what falls: what it adds to that clause became alternatives with `and` on the names of that clause (`e ->` then `| ECall fname args and ... =>`), and the result of that clause became `| otherwise =>`. A clause of names only whose guards fell got the later clauses as alternatives under its `otherwise`. About 20 were written by hand: a guard on a name (`str starts with fname "__cpu__"`, `b_id >= 10000`, `word builtin mode fname > 0`) that no literal clause between could satisfy went into the general clause as its first guard or alternative; a type with one constructor (`RTypeDef`) took an alternative under `otherwise`.
- Alternatives on several values are written on a tuple, `(a, b) ->`. A tuple made at each call cost 9 times a function with clauses (50 000 000 calls: 1.85 s against 0.20 s). Alternatives on a tuple written in place, every alternative a tuple pattern or `otherwise`, are lifted as a function of the elements (`lift spread alternatives`): 0.32 s. The compiler builds itself in the same time as before (18.1 s against 17.7 s; parse, typecheck and lowering the same, LLVM 0.4 s more).
- `tests/runtime/*.sh` still had guards written with `=` inside the programs they write (missed in 1.1.0, when the gate was not run); they are rewritten.
- The loop rule of FR-COMP-036 reads the clauses of a function. A clause that stops for some values only (`run a 1 k | k <= 2 => a` before the step) cannot be written any more. The cases of AC-8 (`x8`, `y8`, `y11`) write it as one guard block, `| mode == 1 and k <= 2 => a` before the stop: `ridgunc steps` says why it is not taken, as AC-8 asks. Written with an alternative (`mode -> | 1 and k <= 2 => ...`) it is a lifted function, which the rule does not read and `ridgunc steps` does not name: the guard is the form for a step.
- `tests/runtime/run-cases-as-dependency.sh` leaves out a case whose `main` writes a mut field (`s.f = e`): with the type in another module that write is refused (FR-COMP-037), as it must be.
- `--strict` takes a name with `_` bound by an alternative pattern as a local, as the parameter of a clause (libs, 2026-12-05): `strict/names_bound_by_an_alternative_pass_strict_mode`.

