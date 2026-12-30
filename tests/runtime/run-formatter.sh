#!/bin/sh
# @tests TS-COMP-058
# aspect: result, neighbours, errors, targets, context, speed, memory
# `stable format` (src/main/ridgun/lib/tools/formatter.ridgun): the print of S, through the checks of
# a stage of the reading (tests/runtime/reading-stage.sh) on src/test/ridgun/test formatter.ridgun:
#   result, neighbours, errors: the unit checks (see the head of the unit);
#   targets:      the same checks built for LLVM and for the x86-64 encoder;
#   context:      every source of the compiler, of the suites and of the libraries of .stable/deps
#                 that must build formats with no diagnostic, and a second format changes nothing;
#   speed, memory: n lines with comments, blank lines and odd spaces formatted at n = 10 000,
#                 20 000 and 40 000: the lines they give grow by one step, the instructions and the
#                 peak grow as n or n log n (tests/runtime/growth.sh, FR-COMP-047 points 10 to 13); and the same of
#                 n / 40 functions with four pairs of parentheses each that change nothing (FR-TOOL-001).
# Run from the repository root:  sh tests/runtime/run-formatter.sh     RIDGUNC=/path/to/ridgunc
exec sh tests/runtime/reading-stage.sh formatter "format" lines "stable format is the print of S" pairs "pairs of parentheses left out"
