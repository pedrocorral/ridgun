---
id: TS-COMP-068
title: Stage 6, the checks — every rule of T and of strict mode said once at its place, in time and memory near linear
level: functional
covers: [FR-COMP-009, FR-COMP-020, FR-COMP-038, FR-COMP-040, FR-COMP-047]
status: automated
automated_in:
  - tests/runtime/run-checks.sh
---
# TS-COMP-068 — The checks of stage 6

Stage 6 of `docs/compiler/design/08-migration.md`, written on os2/warp (ASSUMPTIONS A123): the
checks of T (`front/check`) and the rules of strict mode, read on S and on T as design 12 says. The
script reads them through `ridgunc dump --stage 6s`, or `--stage 6` for a case marked
`-- no-strict`.

## Preconditions / fixtures
- A compiler built from the line; run `RIDGUNC=<it> sh tests/runtime/run-checks.sh` from the
  repository root (the gate runs it as the group `checks`).

## Acceptance criteria
- AC-1 (errors): each said once, with status 1: a line that drops the value it gives, in strict
  mode (FR-COMP-040 point 3); a guard block whose only line is the otherwise arm (FR-COMP-038);
  reading and showing the elements of a tensor written `Tensor` (FR-COMP-020 point 7).
- AC-2 (result): the cases of a `mut` name used after a send (FR-COMP-009 point 7, ADR-0041) and of
  several values sent or asked as one message (FR-COMP-009 point 2) give no diagnostic.
- AC-3 (context): the dropped value of AC-1 outside strict mode is not said.
- AC-4 (neighbours): every case of `tests/cases` that wants a build error gets its first wanted
  line, but the one FINDINGS E291 keeps open; every case that builds gives no diagnostic, but those
  `tests/runtime/declare-decided.txt` holds.
- AC-5 (speed, memory): a program of n functions, each with a line that drops a value, n from
  1 000 to 4 000: the instructions and the peak grow as n or n log n (FR-COMP-047 points 11 to 13).

Not covered here: targets. Stage 6 reads no target; the build is covered by its own suites.
