#!/bin/sh
# @tests TS-COMP-056, TS-COMP-048
# aspect: result, errors, neighbours, targets, speed, memory, context
# Stage 1b of the reading (front/read/layout, 04 and 08 step 1): the tokens of one file with the
# made tokens of one off-side rule, beside its unit checks (src/test/ridgun/test layout.ridgun):
#   result, errors, neighbours: the unit checks pass (clauses, blocks, lists of options, groups,
#            lines that go on, the breaks before a close, tabs; the faults of FR-COMP-048 AC-1, AC-2,
#            AC-3, AC-5 and of FR-COMP-041 points 7 and 9);
#   targets: on LLVM (x86_64-linux) and on the pure x86-64 encoder (x86_64-elf);
#   the comparison run (08 step 1, FR-COMP-048 AC-6): every source of the compiler and of the
#            suites lays out with no diagnostic, but the cases that must not build
#            (`expect-build-error`);
#   context: the libraries of .stable/deps, the path other projects get them by, are part of the
#            comparison run; the unit checks hold a program with agents;
#   speed:   n lines nested four deep are laid out in time that grows as n, from n = 10 000
#            (tests/runtime/growth.sh: the instructions at n, 2n and 4n, the second step under 2.4
#            times the first);
#   memory:  the peak resident memory, by the same rule, from n = 20 000 (runs of seconds, where a
#            structure that grows by doubling leaves even steps), read when the run ends.
# Run from the repository root:  sh tests/runtime/run-layout.sh     RIDGUNC=/path/to/ridgunc
exec sh tests/runtime/reading-stage.sh layout "lay out" tokens "the layout places every line by one off-side rule in one pass"
