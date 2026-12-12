---
id: TS-COMP-040
title: A line whose value nothing uses must do something
level: functional
covers: [FR-COMP-040]
status: automated
automated_in:
  - tests/cases/functions/a_line_that_drops_a_value_and_does_nothing_does_not_build.ridgun
  - tests/cases/functions/a_line_that_acts_may_drop_its_value.ridgun
  - tests/cases/strict/a_dropped_value_needs_a_mark_in_strict_mode.ridgun
  - tests/cases/tensors/a_fused_value_nothing_uses_does_not_build.ridgun
---
# TS-COMP-040 — A line whose value nothing uses must do something

| Case | AC | What it holds |
|---|---|---|
| `functions/a_line_that_drops_a_value_and_does_nothing_does_not_build` | AC 1 | `report 3` and `report 5 -> ()` stop the build; the message names `report` |
| `functions/a_line_that_acts_may_drop_its_value` | AC 2 | a write of a file, a call of a function that writes, `-> ()` after it, a call of a parameter, a write of a mut field and an `idem ::` call build and run |
| `strict/a_dropped_value_needs_a_mark_in_strict_mode` | AC 3 | `--strict` asks for `-> ()` after a call that gives a text and acts |
| `tensors/a_fused_value_nothing_uses_does_not_build` | AC 1 | a line that is one element-wise value of tensors (a fused loop that only reads) stops the build; a fused write beside it builds (1.1.64, FINDINGS A176); its place is the function (FINDINGS A172) |
| the dependents (by hand, 1.1.2) | AC 4 | the compiler, `stable`, libs, Solstice and Vonkeep build |

## Not covered
- A builtin that is pure but missing from the list makes its callers act: the check misses those lines. No test lists the builtins one by one.
- A dropped value inside a lambda body or a `where` binding is checked as any block; no case of its own.
