# src/main/ridgun/lib/common/extremes.ridgun: function reference

Source: `src/main/ridgun/lib/common/extremes.ridgun` (module `extremes`, 1.1.68.175). It imports nothing, so any module may read it, `common/map` among them.

| Function | Line | What it does |
|---|---|---|
| `lesser of` | 9 | The lesser of two numbers. |
| `greater of` | 14 | The greater of two numbers. |
| `times halved` | 20 | How many times a number halves before nothing is left of it; 1 for one that is not above 1. |
| `hashed` | 25 | A number mixed from a list of numbers by a prime, kept under 2^30 so the product stays in a word. |

**Why a module of its own (STONE law 3: one function for one rule; FINDINGS E719).** Until 1.1.68.174 thirteen functions of twelve files said this rule, under eight names (`larger of`, `higher of`, `wider`, `taller`, `max slot`, `min int`, ...), and some files read it from the file of another stage. One home that imports nothing serves all of them. It is not in `common/compose`, which joins shapes and imports the diagnostics, because `common/map` stands below that file and needs the rule for the height of its trees. It is not in the prelude, which is for programs: a name put there is a name of the language.
