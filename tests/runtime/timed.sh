#!/bin/sh
# Runs a command of ridgunc with --timings, which may stand anywhere on its line: the counter
# `self_kb` of tests/runtime/growth.sh, which reads the peak of the compiler from its last line.
exec "$@" --timings
