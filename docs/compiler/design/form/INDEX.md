# docs/compiler/design/form/ — the joining of every stage, compiled

Each file holds every combiner of one or more stages, written in Ridgun over leaves with empty
bodies. It proves that the form of `09-composition.md` is the language's own: each file builds with
`ridgunc check <file>` (checked with 1.1.68 on 2026-12-13). The types here are stand-ins; the real
ones are in `03-data.md`. The real `compose.ridgun` of a stage starts from its file here.

| File | Holds | Document | Read when |
|---|---|---|---|
| `compose.ridgun` | The general parts of joining: `Out` with `plain`, `then`, `give`, `gather`, `faults`; `each`, `flat`, `until stable … by`, `settle over … with … by` | `09-composition.md` | Before any other file here: they import it |
| `stage1to3.ridgun` | The lexer's loop, the layout fold, the grammar over a cursor with `many`, the declarations | `15-compose-front.md` | Writing stages 1 to 3 |
| `stage4.ridgun` | The reader of names: `read expr`, `read marks`, `read segment`, `pick head` | `10-compose-names.md` | Writing stage 4 |
| `stage5.ridgun` | The inference: `equations`, `solve`, `settle`, `typed`; `hand down` and `fold tree` | `11-compose-types.md` | Writing stage 5 |
| `stage6.ridgun` | The checks: `marks` by `settle over`, the checks beside each other | `12-compose-checks.md` | Writing stage 6 |
| `stage7.ridgun` | The lowering: `lower` with where the value goes, `in order`, `lower match`, `emit` | `13-compose-middle.md` | Writing stage 7 |
| `stage8.ridgun` | The passes on M in a line; `open calls` (`inline`, `simplify`, `specialise`); `modes` by `settle over`; `own function` | `13-compose-middle.md`, `16-optimizations.md` | Writing stage 8 |
| `stage9to11.ridgun` | Layout by kind, one selector, the assembler fold, `link`, the writers; a target as a record that holds functions | `14-compose-back.md` | Writing the back end |
