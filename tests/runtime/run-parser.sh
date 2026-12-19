#!/bin/sh
# @tests TS-COMP-057
# aspect: result, errors, neighbours, targets, speed, memory, context
# Stage 2 of the reading (front/read/parser, cursor, surface; 04 and 08 step 1): the tokens of one
# file, laid out, to S, beside its unit checks (src/test/ridgun/test parser.ridgun):
#   result, errors, neighbours: the unit checks pass (each item kind, each type form, each atom,
#            blocks, guards, alternatives, `||` lines, binds, updates, quotas; the faults of
#            FR-COMP-041 point 11 in their words, one for each fault);
#   targets: on LLVM (x86_64-linux) and on the pure x86-64 encoder (x86_64-elf);
#   the comparison run (08 step 1): every source of the compiler and of the suites parses with no
#            diagnostic, but the cases that must not build (`expect-build-error`);
#   context: the libraries of .stable/deps, the path other projects get them by, are part of the
#            comparison run; the unit checks hold a program with agents;
#   speed:   n lines of items, rows, texts and options are read (lexer, layout, parser) in time that
#            grows as n, from n = 10 000 (tests/runtime/growth.sh: the instructions at n, 2n and 4n,
#            the second step under 2.4 times the first); 10 000 lines more give as many items more;
#            a call nested n deep and a chain of n `::` (`deep`), measured the same way, give back
#            the depth n;
#   memory:  the peak resident memory, by the same rule, from n = 20 000 (runs of seconds, where a
#            structure that grows by doubling leaves even steps), read when the run ends.
# Run from the repository root:  sh tests/runtime/run-parser.sh     RIDGUNC=/path/to/ridgunc
exec sh tests/runtime/reading-stage.sh parser parse items "the parser reads the tokens of a file to S in one pass" deep "a call nested n deep and a chain of n ::" walk "the walk of S over n lines and a call nested n deep"
