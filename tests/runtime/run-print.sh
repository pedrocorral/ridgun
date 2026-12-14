#!/bin/sh
# @tests TS-COMP-058
# aspect: result, errors, neighbours, targets, speed, memory, context
# The printer of 04 stage 2 (front/read/print; 08 step 1e): S back to text, changing spaces and line
# breaks and nothing else, beside its unit checks (src/test/ridgun/test print.ridgun):
#   result, neighbours: the unit checks pass (signatures and clauses, blocks, options on their line
#            and on the lines after a row, `||` lines, binds, quotas, types on one line and on the
#            lines after, lambdas with a block, touching atoms, comments in each place, blank lines);
#   targets: on LLVM (x86_64-linux) and on the pure x86-64 encoder (x86_64-elf);
#   errors:  the round trip (08, the golden test of 04): every source of the compiler, of the suites
#            and of the libraries that parses with no diagnostic is printed, and the print parses
#            with no diagnostic, reads the same S (places apart), keeps its comments in their order,
#            and printed again gives the same text; each fault names the file and the first
#            difference;
#   context: the libraries of .stable/deps, the path other projects get them by, are part of the
#            round trip; the unit checks hold a program with agents;
#   speed:   n lines of items with comments and blank lines are printed (lexer, layout, parser,
#            printer) in time that grows as n: 20 000 lines take less than 3 times 10 000, plus
#            300 ms; 10 000 lines more give as many lines more; a call nested n deep (`deep`), timed
#            the same way, gives a print that grows by the same step;
#   memory:  the peak resident memory of 20 000 lines is less than 2.5 times that of 10 000.
# Run from the repository root:  sh tests/runtime/run-print.sh     RIDGUNC=/path/to/ridgunc
exec sh tests/runtime/reading-stage.sh print "print back to the same tree" lines "the printer writes S back to text that reads the same tree" deep "a call nested n deep"
