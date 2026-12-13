# src/main/ridgun/lib/common/compose.ridgun: function reference

Source: `src/main/ridgun/lib/common/compose.ridgun` (module `compose`, 1.1.68.33, 08 step 1a, TASK-0178). It imports `common.diag`. The shapes of joining of 09 §5 at level 1: they know nothing of Ridgun, and the combiner of every stage is written with them. `form/compose.ridgun` of the design gives the same parts; the lexer of stage 1a (`lex.md`) is their first user.

## Why
09 §5: a combiner holds calls, lambdas that only hand arguments on, and constructors, and no test. `Out T` carries the diagnostics of a step to the next, so no function takes a result apart by hand and none can drop a diagnostic. `line`, `fold` and `beside` are the language itself (`->`, `fold`, `||`) and have no function here.

Tests: `src/test/ridgun/test common.ridgun` (TS-COMP-049, AC-13 to AC-16): each combiner on values written by hand, the order of the diagnostics, and `until stable` over 100 000 steps.

| Function | Line | What it does | Cost and notes |
|---|---|---|---|
| `Out` | 20 | A value and the diagnostics found while it was made, in their order. | The one carrier of diagnostics between steps (09 §5); no other function builds or opens one (K9). |
| `plain` | 23 | A value with no diagnostic. |  |
| `faults` | 27 | A value with the diagnostics found while it was made. |  |
| `then` | 31 | The value of `x` given to `f`; the diagnostics of `x`, then those of `f`. | An operator. |
| `give` | 37 | A function that cannot fail, applied to the value; the diagnostics kept. | An operator. |
| `gather` | 41 | A list of results as one: the values in order, the diagnostics in the order of the list. | One pass over the list. |
| `each` | 45 | One function on every item; the items do not depend on each other. | An operator; `map` of the language. |
| `flat` | 49 | The lists of a list, one after another. |  |
| `until stable` | 57 | `step` repeated from `x` until the measure `size` of the result stays the same. | A loop of constant depth (100 000 steps in the unit test). The measure is taken before the step, so the step is the last use of `x` and may change it in place: a state kept alive across the step was copied by it, and the lexer took the square of its file (FINDINGS B33, fixed in 1.1.68.32 by the moves of OPT-023, and here by the order). |
