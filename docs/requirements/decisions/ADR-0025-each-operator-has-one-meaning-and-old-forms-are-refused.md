---
id: ADR-0025
title: Each operator has one meaning, pattern arms follow `->`, the optional type is `Maybe`; old forms are refused
status: accepted
date: 2026-12-05
supersedes: []
affects:
  - FR-COMP-038
  - FR-COMP-003
  - FR-COMP-024
  - src/main/ridgun/lib/parser.ridgun
  - src/main/ridgun/lib/typecheck.ridgun
  - src/main/ridgun/lib/compiler.ridgun
---
# ADR-0025 — Each operator has one meaning; old forms are refused

## Context
- `=` bound a name and also gave the result of a guard (`| c = e`, since 1.0.99).
- Ridgun had no way to choose by pattern inside an expression. Lambdas could not take a pattern.
- The owner set out the notation on 2026-12-05: guards and arms with `=>`, a value flowing into arms with `->`, arms in parentheses as a function, and `Maybe` / `Nothing` / `Some`.

## Options
1. **Guards and arms with `->`.** `->` is the pipeline: a condition with a pipeline would be ambiguous, and the arrow would get a third meaning.
2. **Guards with `:`.** `:` builds lists (`g:gs`) and separates a field from its type.
3. **A keyword before the arms (`pattern v =>`, `fit v =>`).** Works, but adds a word. `v ->` says the same with the meaning `->` already has.
4. **`=>` for guards and arms, `v ->` before arms (taken).** `=>` already means "gives" in signatures and lambdas. A lambda inside a condition is in parentheses, so the first `=>` outside parentheses ends the condition.

For the optional type:
- `Option` / `None` / `Some` (ML family) and `Maybe` / `Nothing` / `Just` (Haskell) were compared word by word. `Maybe Int` reads as English, `Nothing` is as clear as `None`, and `Some` is clearer than `Just`. `Something` was the exact opposite of `Nothing` but long; `Value`, `Present`, `Found`, `Got` did not pair with `Nothing`; `Void` collides with `()` and means "invalid" in English. Taken: `Maybe` / `Nothing` / `Some`.

For old code:
- **Accept the old forms for a while, with a warning.** Two forms of each thing to keep in the compiler, the docs and the editors.
- **Refuse them (taken).** The owner: backward compatibility is a maintenance problem, and there are few users to keep. The message of each refusal says what to write.

## Decision
- Option 4, `Maybe` / `Nothing` / `Some`, old forms refused.
- Arms in parentheses are lifted to a function, as a lambda is.
- `|.` keeps its meaning (it closes a nested block).
- A condition on an arm is written `| pattern and condition => result` (added the same day). `if` and `when` were not taken: function names are written with spaces (`verify strict if enabled`), and a new keyword would break the names that hold that word. `| pattern | condition` was not taken: `|` stays the start of a branch. `and` already means that both must hold.
- Version 1.1.0.

## Consequences
- All guards and all uses of `Option` / `None` in this repository and in the book are rewritten.
- Other projects (libs, Solstice, Vonkeep) adapt: the note for them is in `/tmp/ridgun-compiler/notas-compilador.md`.
- The editors' colours and the agent skill `implement-code-ridgun` show the new forms.
- Tests: TS-COMP-038, the cases of `tests/cases/arms`.
