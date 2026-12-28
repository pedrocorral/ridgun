---
id: FR-TOOL-009
title: stable test runs first the suites that failed last time and the new ones
type: functional
status: draft
priority: must
domain: TOOL
created: 2026-12-28
depends_on: [FR-TOOL-008]
related: [FR-COMP-006, FR-COMP-034]
tests: []
---
# FR-TOOL-009 — `stable test` runs first what failed last time or is new

## Statement
1. `stable test` SHALL keep, for each test suite of the project, whether it passed or failed the
   last time it ran. The record lives in the output folder of the project and is no source.
2. `stable test` SHALL run first the suites that failed the last time they ran and the suites
   with no record (new ones), in the order of their paths, and after them the other suites, in
   the order of their paths.
3. Every suite SHALL still run, and the summary and the status of `stable test` SHALL be what
   they are without this requirement: only the order changes.
4. The result of a suite SHALL be recorded when that suite ends, so a run that is stopped keeps
   the results of the suites that ended, and the next run starts from them.
5. When point 2 puts some suites before others (some failed last time or are new, and some are
   neither), `stable test` SHALL say so in one line before the first suite: how many go first
   because they failed last time, and how many because they are new. When no suite goes before
   another (all are new, all failed, or none is either) the line is not said.

## Rationale
The suites most likely to fail are the new ones, which have never passed, and those that failed
last time, which are the ones being repaired. Run first, they give the answer that matters in
seconds and not at the end of the whole run: a person who sees one fail again stops the run and
goes back to the code, and does not pay for the suites that were going to pass.

## Acceptance criteria
- AC1: Given a project whose suites `a`, `b`, `c` all passed in the last run, when `stable test`
  runs, then they run in the order `a`, `b`, `c` and no line about an order is said.
- AC2: Given that `c` failed in the last run, when `stable test` runs, then `c` runs first, then
  `a` and `b`, and the line of point 5 says that 1 suite goes first because it failed.
- AC3: Given that a suite `d` is added and `c` failed in the last run, when `stable test` runs,
  then `c` and `d` run first, in the order of their paths, then `a` and `b`.
- AC4: Given that `c` failed and now passes, when `stable test` runs a second time, then `c` runs
  in its place by path, after `a` and `b`.
- AC5: Given a project with no record (its first run, or an output folder that was removed), when
  `stable test` runs, then every suite is new, they run in the order of their paths, no line about
  an order is said (no suite goes before another), and the record is written.
- AC6: Given a run stopped after `c` failed and before `a` ended, when `stable test` runs again,
  then `c` runs first.
- AC7: Given that a suite does not build, when `stable test` runs again, then it is among those
  that failed last time and runs first.
- AC8: In every case above the count of suites passed and failed and the status of `stable test`
  are the same as when the suites run in the order of their paths.

## Constraints & edge cases
- A suite that is no longer in the test folder has no line in the record after the next run.
- A record that cannot be read is taken as no record (AC5), with one line that says so; it never
  stops `stable test`.
- A project whose suites run twice (FR-COMP-034 point 7) has one result for each suite: it passed
  when both runs passed.
- The record is read and written by `stable` alone; the compiler does not know it.

## Out of scope
- Stopping at the first suite that fails. A person stops the run; every suite runs otherwise
  (point 3).
- An order among the checks inside one suite.
- Ordering by how long a suite takes.

## History
- 2026-12-28: written on the owner's decision of that day: the tests that are new or failed last
  time are the first ones run in a new run of the tests. The requirements session added what the
  decision needs to hold and no more: where the record lives, that a stopped run keeps what it
  learned (without it the next run would not know what failed), the order inside each group, and
  the line that says which go first. Not chosen: one group for those that failed and one for the
  new ones, since nothing tells which of the two should go before the other; a record kept in
  the sources, which a person would have to keep out of their commits.
